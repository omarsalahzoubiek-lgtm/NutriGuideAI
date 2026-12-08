import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../plan/data/plan_providers.dart';
import '../../plan/domain/plan.dart';
import '../../plan/domain/plan_dates.dart';
import '../../ramadan/data/ramadan_controller.dart';
import '../../ramadan/domain/ramadan.dart';

/// Keep adjacent days in sync with the saved schedule. Only the nearest
/// future day may fetch missing times; other dates read the cache alone.
final focusWindowsProvider = StreamProvider.autoDispose
    .family<List<MealWindowSpan>, ({String date, bool fetchMissing})>((
      ref,
      request,
    ) {
      final date = request.date;
      final ramadan = ref.watch(
        weekPlansProvider.select(
          (plans) =>
              plans.asData?.value.any(
                (plan) => plan.planDate == date && plan.isRamadan,
              ) ??
              false,
        ),
      );
      if (ramadan) {
        return Stream<List<MealWindowSpan>>.value(
          ramadanWindows(date, ref.watch(ramadanProvider)),
        );
      }
      final repository = ref.watch(todayRepositoryProvider);
      var checkedCache = false;
      return repository.watchWindows(date).map((cached) {
        if (!checkedCache) {
          checkedCache = true;
          if (cached.isEmpty && request.fetchMissing) {
            unawaited(
              repository
                  .refreshDay(dateFromIso(date))
                  .catchError((Object _) {}),
            );
          }
        }
        return cached;
      });
    });
