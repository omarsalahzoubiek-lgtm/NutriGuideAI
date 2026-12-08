import '../../plan/domain/meal_timing.dart';
import '../../plan/domain/plan.dart';
import '../../plan/domain/plan_dates.dart';

class FocusMeal {
  const FocusMeal({
    required this.plan,
    required this.item,
    required this.window,
    required this.startsAt,
    required this.endsAt,
    required this.upcoming,
  });

  final DayPlan plan;
  final PlanItem item;
  final MealWindowSpan window;
  final DateTime startsAt;
  final DateTime endsAt;
  final bool upcoming;

  double progress(DateTime now) {
    final duration = endsAt.difference(startsAt).inMinutes;
    if (duration <= 0) return 1;
    return (now.difference(startsAt).inMinutes / duration)
        .clamp(0, 1)
        .toDouble();
  }
}

/// Select only timed, unlogged meals. Use the dates on the saved windows so
/// a late evening window can cross midnight without turning into tomorrow.
FocusMeal? selectFocusMeal({
  required Iterable<DayPlan> plans,
  required Iterable<MealWindowSpan> windows,
  required DateTime now,
  required bool Function(PlanItem) isLogged,
}) {
  final minute = DateTime(now.year, now.month, now.day, now.hour, now.minute);
  FocusMeal? current;
  FocusMeal? upcoming;
  for (final plan in plans) {
    for (final item in plan.items) {
      if (isLogged(item)) continue;
      for (final window in windows) {
        if (window.date != plan.planDate || window.slot != item.slot) continue;
        if (window.start.isEmpty || window.end.isEmpty) continue;
        final day = dateFromIso(window.date);
        final start = clockMinutes(window.start);
        var end = clockMinutes(window.end);
        if (end < start) end += 24 * 60;
        final startsAt = DateTime(day.year, day.month, day.day, 0, start);
        final endsAt = DateTime(day.year, day.month, day.day, 0, end);
        if (minute.isAfter(endsAt)) continue;
        final candidate = FocusMeal(
          plan: plan,
          item: item,
          window: window,
          startsAt: startsAt,
          endsAt: endsAt,
          upcoming: minute.isBefore(startsAt),
        );
        if (!candidate.upcoming) {
          if (current == null || startsAt.isBefore(current.startsAt)) {
            current = candidate;
          }
        } else if (upcoming == null || startsAt.isBefore(upcoming.startsAt)) {
          upcoming = candidate;
        }
      }
    }
  }
  return current ?? upcoming;
}
