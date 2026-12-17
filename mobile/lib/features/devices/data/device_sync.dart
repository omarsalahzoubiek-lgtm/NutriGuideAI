import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/api/manual/sync_models.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/connection_native.dart'
    if (dart.library.js_interop) '../../../core/db/connection_web.dart';
import '../../../core/db/database_key_store.dart';
import '../../../core/db/database_provider.dart';
import '../../../core/emergency.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/sync/outbox_store.dart';
import '../../../core/sync/sync_engine.dart';
import '../../auth/domain/session.dart';
import '../../auth/presentation/session_controller.dart';
import '../../health/data/health_repository.dart';
import '../../health/domain/reading.dart';
import '../../logging/data/logging_providers.dart';
import '../../plan/data/user_context.dart';
import '../../reminders/data/notifications_gateway.dart';
import '../../reminders/data/reminders_controller.dart';
import '../../weight/data/weight_repository.dart';
import '../domain/health_sync.dart';
import 'health_gateway.dart';
import 'plugin_health_gateway.dart';
import 'sample_health_gateway.dart';

const readingAlertId = 810;
const morningSummaryId = 811;
const _healthSyncTask = 'health-sync';

/// What the devices screen remembers between launches.
class DeviceStore {
  DeviceStore(this._prefs);

  final SharedPreferences _prefs;

  static const _connected = 'ng.devices.connected';
  static const _types = 'ng.devices.types';
  static const _lastSync = 'ng.devices.last_sync';
  static const _seen = 'ng.devices.seen';
  static const _morning = 'ng.devices.morning';
  static const _alertBp = 'ng.devices.alert.bp';
  static const _alertGlucose = 'ng.devices.alert.glucose';

  bool get connected => _prefs.getBool(_connected) ?? false;

  Future<void> setConnected(bool value) => _prefs.setBool(_connected, value);

  bool get morning => _prefs.getBool(_morning) ?? true;

  Future<void> setMorning(bool value) => _prefs.setBool(_morning, value);

  Set<HcType> get types {
    final stored = _prefs.getStringList(_types);
    if (stored == null) {
      return HcType.values.toSet();
    }
    return <HcType>{
      for (final name in stored)
        for (final type in HcType.values)
          if (type.name == name) type,
    };
  }

  Future<void> setTypes(Set<HcType> types) {
    return _prefs.setStringList(_types, <String>[
      for (final type in types) type.name,
    ]);
  }

  DateTime? get lastSync {
    final raw = _prefs.getString(_lastSync);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setLastSync(DateTime value) =>
      _prefs.setString(_lastSync, value.toUtc().toIso8601String());

  DateTime? alertAt(String kind) {
    final raw = _prefs.getString(kind == 'glucose' ? _alertGlucose : _alertBp);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setAlertAt(String kind, DateTime value) {
    return _prefs.setString(
      kind == 'glucose' ? _alertGlucose : _alertBp,
      value.toUtc().toIso8601String(),
    );
  }

  Set<String> get seen =>
      (_prefs.getStringList(_seen) ?? const <String>[]).toSet();

  Future<void> remember(Set<String> ids) {
    final kept = ids.toList();
    final start = kept.length > 500 ? kept.length - 500 : 0;
    return _prefs.setStringList(_seen, kept.sublist(start));
  }
}

/// Reads Health Connect and queues the result through the outbox.
class HealthSync {
  HealthSync({
    required this.gateway,
    required this.database,
    required this.outbox,
    required this.notifications,
    required this.wakeMinutes,
    this.onQueued,
    Future<SharedPreferences> Function()? preferences,
    DateTime Function()? now,
  }) : _preferences = preferences ?? SharedPreferences.getInstance,
       _now = now ?? DateTime.now;

  final HealthGateway gateway;
  final AppDatabase database;
  final OutboxStore outbox;
  final NotificationsGateway notifications;
  final int Function() wakeMinutes;
  final void Function()? onQueued;
  final Future<SharedPreferences> Function() _preferences;
  final DateTime Function() _now;

  Future<DateTime?> syncNow() async {
    final prefs = DeviceStore(await _preferences());
    if (!prefs.connected) {
      return prefs.lastSync;
    }
    final types = prefs.types;
    if (types.isEmpty) {
      return prefs.lastSync;
    }
    final now = _now();
    final records = await gateway.changes(since: prefs.lastSync, types: types);
    final seen = prefs.seen;
    final stored = await (database.select(
      database.healthReadings,
    )..where((t) => t.externalId.isNotNull())).get();
    for (final row in stored) {
      final id = row.externalId;
      if (id != null) {
        seen.add(id);
      }
    }
    final arabic = await _arabic();
    final planned = planHealthSync(
      records: records,
      seen: seen,
      now: now,
      zoneOffset: now.timeZoneOffset,
      lastBpAlert: prefs.alertAt('bp'),
      lastGlucoseAlert: prefs.alertAt('glucose'),
    );
    await _apply(planned, now);
    await prefs.remember(seen);
    if (planned.lastBpAlert != null) {
      await prefs.setAlertAt('bp', planned.lastBpAlert!);
    }
    if (planned.lastGlucoseAlert != null) {
      await prefs.setAlertAt('glucose', planned.lastGlucoseAlert!);
    }
    await prefs.setLastSync(now);
    await _notify(planned, now, arabic: arabic, morning: prefs.morning);
    onQueued?.call();
    return now;
  }

  Future<void> _apply(PlannedSync planned, DateTime now) async {
    await database.transaction(() async {
      for (final item in planned.readings) {
        final draft = item.draft;
        final clientUuid = outbox.newId();
        final verdict = draft.classify();
        await database
            .into(database.healthReadings)
            .insertOnConflictUpdate(
              HealthReadingsCompanion.insert(
                clientUuid: clientUuid,
                kind: draft.kind.wire,
                systolic: Value(draft.systolic),
                diastolic: Value(draft.diastolic),
                pulse: Value(draft.pulse),
                glucoseMgdl: Value(draft.glucoseMgdl),
                glucoseContext: Value(draft.glucoseContext?.wire),
                note: Value(draft.note),
                measuredAt: draft.measuredAt.toUtc(),
                updatedAt: now.toUtc(),
                category: verdict.category.wire,
                urgent: verdict.urgent,
                state: logPending,
                source: Value(draft.source),
                externalId: Value(draft.externalId),
                deviceName: Value(draft.deviceName),
              ),
            );
        await outbox.enqueue(
          ReadingCreateOp(
            opId: outbox.newId(),
            clientUuid: clientUuid,
            values: ReadingValues(
              kind: draft.kind.wire,
              measuredAt: draft.measuredAt,
              updatedAt: now,
              systolic: draft.systolic,
              diastolic: draft.diastolic,
              pulse: draft.pulse,
              glucoseMgdl: draft.glucoseMgdl,
              glucoseContext: draft.glucoseContext?.wire,
              source: draft.source,
              externalId: draft.externalId,
              deviceName: draft.deviceName,
            ),
          ),
          clientUuid: clientUuid,
          entityRef: readingRef(clientUuid),
        );
      }
      for (final weight in planned.weights) {
        await outbox.enqueue(
          WeightPutOp(
            opId: outbox.newId(),
            measuredOn: weight.day,
            weightKg: weight.kg,
            updatedAt: weight.updatedAt,
            source: 'HEALTH_CONNECT',
            externalId: weight.externalId,
            deviceName: weight.deviceName,
          ),
          entityRef: weightRef(weight.day),
        );
        await database
            .into(database.weights)
            .insertOnConflictUpdate(
              WeightsCompanion.insert(
                measuredOn: weight.day,
                weightKg: weight.kg,
                updatedAt: weight.updatedAt.toUtc(),
                state: logPending,
              ),
            );
      }
      for (final entry in planned.days.entries) {
        final day = entry.value;
        if (day.steps == null &&
            day.sleepMinutes == null &&
            day.restingHr == null) {
          continue;
        }
        await outbox.enqueue(
          ActivityPutOp(
            opId: outbox.newId(),
            day:
                '${entry.key.year.toString().padLeft(4, '0')}-'
                '${entry.key.month.toString().padLeft(2, '0')}-'
                '${entry.key.day.toString().padLeft(2, '0')}',
            updatedAt: now,
            steps: day.steps,
            sleepMinutes: day.sleepMinutes,
            restingHr: day.restingHr,
          ),
        );
      }
    });
  }

  Future<void> _notify(
    PlannedSync planned,
    DateTime now, {
    required bool arabic,
    required bool morning,
  }) async {
    final alert = planned.readings.where((item) => item.alert).toList();
    if (alert.isNotEmpty) {
      final urgent = alert.any((item) => item.draft.classify().urgent);
      await notifications.showNow(
        id: readingAlertId,
        title: arabic ? 'قراءتك مرتفعة' : 'Your reading is high',
        body: arabic
            ? 'أعد القياس بعد 5 دقائق وأنت مرتاح. إذا استمرت أو شعرت بأعراض، راجع طبيبك.'
            : 'Measure again after 5 minutes while resting. If it stays high or you feel symptoms, see your doctor.',
        route: '/health',
        actionId: urgent ? 'ambulance' : null,
        actionLabel: urgent ? ambulanceActionLabel(arabic: arabic) : null,
      );
    }
    if (!morning) {
      await notifications.cancel(morningSummaryId);
      return;
    }
    final wake = wakeMinutes();
    final overnight = <ReadingDraft>[
      for (final item in planned.readings)
        if (!item.draft.measuredAt.isAfter(now) &&
            now.difference(item.draft.measuredAt) <= const Duration(hours: 12))
          item.draft,
    ];
    await notifications.scheduleDaily(
      id: morningSummaryId,
      hour: wake ~/ 60,
      minute: wake % 60,
      title: arabic ? 'ملخص الصباح' : 'Morning summary',
      body: morningSummary(
        sleepMinutes: planned.sleepMinutes,
        overnight: overnight,
        arabic: arabic,
      ),
      route: '/health',
    );
  }

  Future<bool> _arabic() async {
    final prefs = await _preferences();
    final code = prefs.getString(localePreferenceKey);
    return code != 'en';
  }
}

final healthGatewayProvider = Provider<HealthGateway>((Ref ref) {
  const samples = bool.fromEnvironment('HEALTH_SAMPLES');
  if (samples) {
    return const SampleHealthGateway();
  }
  return PluginHealthGateway();
});

final healthSyncProvider = Provider<HealthSync>((ref) {
  return HealthSync(
    gateway: ref.watch(healthGatewayProvider),
    database: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxStoreProvider),
    notifications: ref.watch(notificationsGatewayProvider),
    wakeMinutes: () => ref.read(userContextProvider)?.wakeMinutes ?? 7 * 60,
    onQueued: () => ref.read(syncTriggerProvider).soon(),
  );
});

/// Syncs on open and resumes, and registers the hourly worker.
final healthSyncLifecycleProvider = Provider<void>((ref) {
  if (kIsWeb || Platform.environment.containsKey('FLUTTER_TEST')) {
    return;
  }
  var workerReady = false;
  Future<void> run() async {
    final session = ref.read(sessionControllerProvider);
    if (session is! SignedIn || !session.hasProfile) {
      return;
    }
    final prefs = DeviceStore(await SharedPreferences.getInstance());
    if (!prefs.connected) {
      return;
    }
    if (!workerReady) {
      workerReady = true;
      try {
        await Workmanager().initialize(healthSyncDispatcher);
        await Workmanager().registerPeriodicTask(
          _healthSyncTask,
          _healthSyncTask,
          frequency: const Duration(minutes: 60),
          constraints: Constraints(requiresBatteryNotLow: true),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        );
      } on Object {
        // The in-app sync still runs when the worker cannot be registered.
      }
    }
    try {
      await ref.read(healthSyncProvider).syncNow();
    } on Object {
      // The next resume tries again.
    }
  }

  final observer = _HealthObserver((AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(run());
    }
  });
  WidgetsBinding.instance.addObserver(observer);
  ref.onDispose(() => WidgetsBinding.instance.removeObserver(observer));
  ref.listen(sessionControllerProvider, (SessionState? _, SessionState next) {
    if (next is SignedIn && next.hasProfile) {
      unawaited(run());
    }
  });
  Future<void>.microtask(run);
});

class _HealthObserver extends WidgetsBindingObserver {
  _HealthObserver(this._onState);

  final void Function(AppLifecycleState state) _onState;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _onState(state);
}

@pragma('vm:entry-point')
void healthSyncDispatcher() {
  Workmanager().executeTask((String task, Map<String, dynamic>? input) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await runBackgroundHealthSync();
      return true;
    } on Object {
      return false;
    }
  });
}

/// The hourly worker. It writes the outbox; the app sends it on the next open.
Future<void> runBackgroundHealthSync() async {
  final prefs = DeviceStore(await SharedPreferences.getInstance());
  if (!prefs.connected) {
    return;
  }
  final database = AppDatabase(
    await openConnection(SecureDatabaseKeyStore(SecureStore())),
  );
  try {
    const samples = bool.fromEnvironment('HEALTH_SAMPLES');
    final sync = HealthSync(
      gateway: samples ? const SampleHealthGateway() : PluginHealthGateway(),
      database: database,
      outbox: OutboxStore(database),
      notifications: PluginNotificationsGateway(),
      wakeMinutes: () => 7 * 60,
    );
    await sync.syncNow();
  } finally {
    await database.close();
  }
}
