import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/kit.dart';
import '../data/device_sync.dart';
import '../data/health_gateway.dart';
import '../domain/health_sync.dart';

/// «الأجهزة الذكية»: connect Health Connect, choose what to read, sync now.
class DevicesScreen extends StatefulWidget {
  const DevicesScreen({
    required this.gateway,
    this.lastSync,
    this.onSync,
    this.onOpenStore,
    this.initiallyConnected = false,
    this.initialTypes,
    this.morning = true,
    this.onConnected,
    this.onTypes,
    this.onMorning,
    super.key,
  });

  final HealthGateway gateway;
  final DateTime? lastSync;
  final Future<void> Function()? onSync;
  final Future<void> Function()? onOpenStore;
  final bool initiallyConnected;
  final Set<HcType>? initialTypes;
  final bool morning;
  final Future<void> Function(bool value)? onConnected;
  final ValueChanged<Set<HcType>>? onTypes;
  final ValueChanged<bool>? onMorning;

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  HcAvailability? _availability;
  late bool _connected;
  late bool _morning;
  var _busy = false;
  late final Set<HcType> _types;

  @override
  void initState() {
    super.initState();
    _connected = widget.initiallyConnected;
    _morning = widget.morning;
    _types = Set<HcType>.of(widget.initialTypes ?? HcType.values);
    unawaited(_load());
  }

  Future<void> _load() async {
    final availability = await widget.gateway.availability();
    if (mounted) {
      setState(() => _availability = availability);
    }
  }

  Future<void> _connect() async {
    setState(() => _busy = true);
    final granted = await widget.gateway.request(_types);
    if (granted) {
      await widget.onConnected?.call(true);
    }
    if (mounted) {
      setState(() {
        _connected = granted;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final availability = _availability;
    return AppScaffold(
      key: const Key('devices-screen'),
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(l10n.devicesTitle),
        backgroundColor: colors.bg,
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 8, 18, 24),
        children: <Widget>[
          AppCard(
            child: Text(
              l10n.devicesExplain,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
          if (availability == null)
            const Center(child: CircularProgressIndicator())
          else if (availability == HcAvailability.missing) ...<Widget>[
            AppCard(
              key: const Key('devices-missing'),
              child: Text(
                l10n.devicesMissing,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('devices-install'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: widget.onOpenStore,
              child: Text(l10n.devicesInstall),
            ),
          ] else if (!_connected) ...<Widget>[
            FilledButton(
              key: const Key('devices-connect'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _busy ? null : () => unawaited(_connect()),
              child: Text(l10n.devicesConnect),
            ),
          ] else ...<Widget>[
            for (final type in HcType.values)
              SwitchListTile(
                key: Key('devices-type-${type.name}'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _typeLabel(l10n, type),
                  style: const TextStyle(fontSize: 16),
                ),
                value: _types.contains(type),
                onChanged: (bool on) {
                  setState(() {
                    if (on) {
                      _types.add(type);
                    } else {
                      _types.remove(type);
                    }
                  });
                  widget.onTypes?.call(_types);
                },
              ),
            if (widget.lastSync != null)
              Text(
                l10n.devicesLastSync,
                key: const Key('devices-last-sync'),
                style: TextStyle(fontSize: 15, color: colors.fg2),
              ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('devices-sync'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: widget.onSync == null
                  ? null
                  : () => unawaited(widget.onSync!()),
              child: Text(l10n.devicesSyncNow),
            ),
            SwitchListTile(
              key: const Key('devices-morning'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.devicesMorning,
                style: const TextStyle(fontSize: 16),
              ),
              value: _morning,
              onChanged: (bool on) {
                setState(() => _morning = on);
                widget.onMorning?.call(on);
              },
            ),
            TextButton(
              key: const Key('devices-disconnect'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () async {
                await widget.gateway.revoke();
                await widget.onConnected?.call(false);
                if (mounted) {
                  setState(() => _connected = false);
                }
              },
              child: Text(l10n.devicesDisconnect),
            ),
          ],
          const SizedBox(height: 16),
          AppCard(
            key: const Key('devices-notice'),
            tint: colors.miss,
            child: Text(
              l10n.devicesNotice,
              style: const TextStyle(fontSize: 15, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// The route's screen: the gateway and the last sync come from the phone.
class DevicesRoute extends ConsumerStatefulWidget {
  const DevicesRoute({super.key});

  @override
  ConsumerState<DevicesRoute> createState() => _DevicesRouteState();
}

class _DevicesRouteState extends ConsumerState<DevicesRoute> {
  DeviceStore? _store;
  DateTime? _lastSync;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final store = DeviceStore(await SharedPreferences.getInstance());
    if (mounted) {
      setState(() {
        _store = store;
        _lastSync = store.lastSync;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    if (store == null) {
      return const AppScaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return DevicesScreen(
      gateway: ref.watch(healthGatewayProvider),
      lastSync: _lastSync,
      initiallyConnected: store.connected,
      initialTypes: store.types,
      morning: store.morning,
      onConnected: store.setConnected,
      onTypes: (Set<HcType> types) => unawaited(store.setTypes(types)),
      onMorning: (bool on) => unawaited(store.setMorning(on)),
      onSync: () async {
        final synced = await ref.read(healthSyncProvider).syncNow();
        if (mounted && synced != null) {
          setState(() => _lastSync = synced);
        }
      },
    );
  }
}

/// Used until the Health Connect plugin is wired on this build.
class MissingHealthGateway implements HealthGateway {
  const MissingHealthGateway();

  @override
  Future<HcAvailability> availability() async => HcAvailability.missing;

  @override
  Future<List<HcRecord>> changes({
    required DateTime? since,
    required Set<HcType> types,
  }) async => const <HcRecord>[];

  @override
  Future<bool> request(Set<HcType> types) async => false;

  @override
  Future<void> revoke() async {}
}

String _typeLabel(AppLocalizations l10n, HcType type) {
  return switch (type) {
    HcType.bloodPressure => l10n.healthBp,
    HcType.glucose => l10n.healthGlucose,
    HcType.heartRate => l10n.devicesHeart,
    HcType.sleep => l10n.devicesSleep,
    HcType.steps => l10n.devicesSteps,
    HcType.weight => l10n.weightTitle,
  };
}
