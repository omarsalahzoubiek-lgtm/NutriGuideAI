import 'package:drift/drift.dart';

import '../../../core/api/manual/sync_models.dart';
import '../../../core/db/app_database.dart' as db;
import '../../../core/sync/outbox_store.dart';
import '../../../core/sync/sync_engine.dart';
import '../../plan/domain/plan.dart';
import '../../plan/domain/plan_dates.dart';
import '../domain/logging.dart';

/// Logs and undoes plan meals (Decisions #263, #265). Each action stores its
/// row and its outbox operation in one transaction.
class LoggingRepository {
  LoggingRepository(
    this._database,
    this._outbox, {
    DateTime Function()? now,
    this._onAction,
  }) : _now = now ?? DateTime.now;

  final db.AppDatabase _database;
  final OutboxStore _outbox;
  final DateTime Function() _now;
  final void Function()? _onAction;

  /// Logs [item] as eaten: [factor] of the planned portion, at
  /// [consumedAt] (now by default). A second tap on an eaten item does
  /// nothing.
  Future<void> logPlanItem(
    PlanItem item, {
    double factor = 1,
    DateTime? consumedAt,
  }) async {
    final servings = item.servingsMultiplier * factor;
    if (servings <= 0 || servings > 10) {
      throw const LoggingException('servings');
    }
    final at = consumedAt ?? _now();
    var queued = false;
    await _database.transaction(() async {
      final logs = await _rowsForItem(item.planItemId);
      if (logs.any((db.ConsumptionLog row) => row.state != logDeleting)) {
        return;
      }
      final clientUuid = _outbox.newId();
      await _database
          .into(_database.consumptionLogs)
          .insert(
            db.ConsumptionLogsCompanion.insert(
              clientUuid: clientUuid,
              kind: 'PLAN_ITEM',
              planItemId: Value(item.planItemId),
              mealId: Value(item.mealId),
              logDate: item.planDate,
              slot: Value(item.slot),
              servingsConsumed: Value(servings),
              consumedAt: at.toUtc(),
              name: Value(item.mealName),
              state: logPending,
            ),
          );
      await _outbox.enqueue(
        PlanItemLogCreateOp(
          opId: _outbox.newId(),
          clientUuid: clientUuid,
          planItemId: item.planItemId,
          servingsConsumed: servings,
          consumedAt: at,
        ),
        clientUuid: clientUuid,
        entityRef: consumptionRef(clientUuid),
      );
      queued = true;
    });
    if (queued) {
      _onAction?.call();
    }
  }

  /// Logs a catalog meal the plan did not hold (#272). The row carries the
  /// snapshot's per-serving server values × [servings] until the server's
  /// own values replace them.
  Future<void> logMeal({
    required int mealId,
    required String name,
    required double servings,
    required String slot,
    required double kcalPerServing,
    required double proteinPerServing,
    required double carbPerServing,
    required double fatPerServing,
  }) async {
    if (servings <= 0 || servings > 10) {
      throw const LoggingException('servings');
    }
    final at = _now();
    await _database.transaction(() async {
      final clientUuid = _outbox.newId();
      await _database
          .into(_database.consumptionLogs)
          .insert(
            db.ConsumptionLogsCompanion.insert(
              clientUuid: clientUuid,
              kind: 'MEAL',
              mealId: Value(mealId),
              logDate: isoDate(dateOnly(at)),
              slot: Value(slot),
              servingsConsumed: Value(servings),
              consumedAt: at.toUtc(),
              name: Value(name),
              kcal: Value(kcalPerServing * servings),
              proteinG: Value(proteinPerServing * servings),
              carbG: Value(carbPerServing * servings),
              fatG: Value(fatPerServing * servings),
              state: logPending,
            ),
          );
      await _outbox.enqueue(
        MealLogCreateOp(
          opId: _outbox.newId(),
          clientUuid: clientUuid,
          mealId: mealId,
          servingsConsumed: servings,
          consumedAt: at,
          slot: slot,
        ),
        clientUuid: clientUuid,
        entityRef: consumptionRef(clientUuid),
      );
    });
    _onAction?.call();
  }

  /// Queue a private one-time meal with its reviewed recipe, not a mutable
  /// library id. Unknown nutrition is left null until the server confirms.
  Future<void> logCustomMeal({
    required Map<String, Object?> meal,
    required double servings,
    String? slot,
  }) async {
    if (!servings.isFinite || servings < 0.001 || servings > 10) {
      throw const LoggingException('servings');
    }
    final at = _now();
    final manual = meal['nutrients'];
    double? value(String key) {
      final raw = manual is Map ? manual[key] : null;
      return raw is num ? raw.toDouble() * servings : null;
    }

    await _database.transaction(() async {
      final clientUuid = _outbox.newId();
      await _database
          .into(_database.consumptionLogs)
          .insert(
            db.ConsumptionLogsCompanion.insert(
              clientUuid: clientUuid,
              kind: 'CUSTOM',
              logDate: isoDate(dateOnly(at)),
              slot: Value(slot),
              servingsConsumed: Value(servings),
              consumedAt: at.toUtc(),
              name: Value(meal['name'] as String),
              kcal: Value(value('kcal')),
              proteinG: Value(value('protein_g')),
              carbG: Value(value('carb_g')),
              fatG: Value(value('fat_g')),
              state: logPending,
            ),
          );
      await _outbox.enqueue(
        CustomMealCreateOp(
          opId: _outbox.newId(),
          clientUuid: clientUuid,
          meal: meal,
          servings: servings,
          consumedAt: at,
          slot: slot,
        ),
        clientUuid: clientUuid,
        entityRef: consumptionRef(clientUuid),
      );
    });
    _onAction?.call();
  }

  /// Queue a log of an immutable assigned meal. The server validates the
  /// assignment and calculates its snapshot, including unknown nutrients.
  Future<void> logCustomPlannedMeal({
    required int itemId,
    required String name,
    required String date,
    required String slot,
    required double servings,
    required Map<String, dynamic> totals,
  }) async {
    final at = _now();
    if (date != isoDate(dateOnly(at)) ||
        !servings.isFinite ||
        servings < 0.001 ||
        servings > 10) {
      throw const LoggingException('custom_plan_item');
    }
    double? value(String key) => (totals[key] as num?)?.toDouble();
    var queued = false;
    await _database.transaction(() async {
      if ((await _outbox.customPlanCreates()).containsKey(itemId)) return;
      final uuid = _outbox.newId();
      await _database
          .into(_database.consumptionLogs)
          .insert(
            db.ConsumptionLogsCompanion.insert(
              clientUuid: uuid,
              kind: 'CUSTOM',
              logDate: date,
              slot: Value(slot),
              consumedAt: at.toUtc(),
              name: Value(name),
              servingsConsumed: Value(servings),
              kcal: Value(value('kcal')),
              proteinG: Value(value('protein_g')),
              carbG: Value(value('carb_g')),
              fatG: Value(value('fat_g')),
              state: logPending,
            ),
          );
      await _outbox.enqueue(
        CustomMealCreateOp(
          opId: _outbox.newId(),
          clientUuid: uuid,
          customPlanItemId: itemId,
          servings: servings,
          consumedAt: at,
        ),
        clientUuid: uuid,
        entityRef: consumptionRef(uuid),
      );
      queued = true;
    });
    if (queued) _onAction?.call();
  }

  /// Undoes one log by its id, with the same rule as [undo].
  Future<void> undoLog(String clientUuid) async {
    var queued = false;
    await _database.transaction(() async {
      final row = await (_database.select(
        _database.consumptionLogs,
      )..where((t) => t.clientUuid.equals(clientUuid))).getSingleOrNull();
      if (row == null || row.state == logDeleting) {
        return;
      }
      queued = await _undoRow(row);
    });
    if (queued) {
      _onAction?.call();
    }
  }

  /// Returns true when a delete was queued.
  Future<bool> _undoRow(db.ConsumptionLog row) async {
    final serverId = row.serverLogId;
    if (serverId == null) {
      await _dropUnsent(row.clientUuid);
      return false;
    }
    await (_database.update(_database.consumptionLogs)
          ..where((t) => t.clientUuid.equals(row.clientUuid)))
        .write(const db.ConsumptionLogsCompanion(state: Value(logDeleting)));
    await _outbox.enqueue(
      ConsumptionDeleteOp(opId: _outbox.newId(), logId: serverId),
      clientUuid: row.clientUuid,
      entityRef: consumptionRef(row.clientUuid),
    );
    return true;
  }

  /// Undoes the log of [planItemId]. A log the server has not confirmed is
  /// dropped together with its queued create; a confirmed log queues a
  /// delete (compaction, Decision #263).
  Future<void> undo(int planItemId) async {
    var queued = false;
    await _database.transaction(() async {
      final rows = await _rowsForItem(planItemId);
      for (final row in rows) {
        if (row.state == logDeleting) {
          continue;
        }
        if (await _undoRow(row)) {
          queued = true;
        }
      }
    });
    if (queued) {
      _onAction?.call();
    }
  }

  /// Drops a log the server refused, with its rejected operation.
  Future<void> discard(String clientUuid) async {
    await _database.transaction(() async {
      await _dropUnsent(clientUuid);
    });
  }

  Future<void> _dropUnsent(String clientUuid) async {
    final ops = await _outbox.forEntity(consumptionRef(clientUuid));
    await _outbox.remove(<String>[for (final op in ops) op.opId]);
    await (_database.delete(
      _database.consumptionLogs,
    )..where((t) => t.clientUuid.equals(clientUuid))).go();
  }

  Future<List<db.ConsumptionLog>> _rowsForItem(int planItemId) {
    return (_database.select(
      _database.consumptionLogs,
    )..where((t) => t.planItemId.equals(planItemId))).get();
  }

  Stream<List<LoggedMeal>> watchDate(String date) {
    final query = _database.select(_database.consumptionLogs)
      ..where((t) => t.logDate.equals(date));
    return query.watch().map(
      (List<db.ConsumptionLog> rows) => <LoggedMeal>[
        for (final row in rows) loggedMealFromRow(row),
      ],
    );
  }

  Future<List<RejectedLog>> rejectedLogs() async {
    final ops = await _outbox.rejected();
    final logs = <RejectedLog>[];
    for (final op in ops) {
      final code = op.lastErrorCode ?? 'REJECTED';
      final clientUuid = op.clientUuid;
      if (op.opType.startsWith('WATER_')) {
        final row = clientUuid == null
            ? null
            : await (_database.select(_database.waterLogs)
                    ..where((t) => t.clientUuid.equals(clientUuid)))
                  .getSingleOrNull();
        logs.add(
          RejectedLog(
            opId: op.opId,
            kind: RejectedKind.water,
            code: code,
            clientUuid: clientUuid,
            amountMl: row?.amountMl,
          ),
        );
        continue;
      }
      if (op.opType == 'WEIGHT_PUT') {
        final weight = op.payload['weight_kg'];
        logs.add(
          RejectedLog(
            opId: op.opId,
            kind: RejectedKind.weight,
            code: code,
            weightKg: weight is num ? weight.toDouble() : null,
          ),
        );
        continue;
      }
      // A refused reading is marked in the readings list, where it is
      // edited or deleted.
      if (clientUuid == null || op.opType.startsWith('READING_')) {
        continue;
      }
      final row = await (_database.select(
        _database.consumptionLogs,
      )..where((t) => t.clientUuid.equals(clientUuid))).getSingleOrNull();
      logs.add(
        RejectedLog(
          opId: op.opId,
          kind: RejectedKind.meal,
          code: code,
          clientUuid: clientUuid,
          mealName: row?.name,
          slot: row?.slot,
        ),
      );
    }
    return logs;
  }

  /// «حذف» on a refused record: the operation and the row it concerns.
  Future<void> discardRejected(RejectedLog log) async {
    await _database.transaction(() async {
      await _outbox.remove(<String>[log.opId]);
      final clientUuid = log.clientUuid;
      switch (log.kind) {
        case RejectedKind.meal:
          if (clientUuid != null) {
            await _dropUnsent(clientUuid);
          }
        case RejectedKind.water:
          if (clientUuid != null) {
            // A refused delete leaves the confirmed glass in place.
            await (_database.delete(_database.waterLogs)..where(
                  (t) =>
                      t.clientUuid.equals(clientUuid) &
                      t.state.equals(logRejected),
                ))
                .go();
          }
        case RejectedKind.weight:
          await (_database.delete(
            _database.weights,
          )..where((t) => t.state.equals(logPending))).go();
      }
    });
  }
}

LoggedMeal loggedMealFromRow(db.ConsumptionLog row) {
  return LoggedMeal(
    clientUuid: row.clientUuid,
    serverLogId: row.serverLogId,
    kind: row.kind,
    planItemId: row.planItemId,
    mealId: row.mealId,
    logDate: row.logDate,
    slot: row.slot,
    servingsConsumed: row.servingsConsumed,
    consumedAt: row.consumedAt,
    name: row.name,
    kcal: row.kcal,
    proteinG: row.proteinG,
    carbG: row.carbG,
    fatG: row.fatG,
    state: row.state,
  );
}
