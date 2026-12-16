import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/motion.dart';
import '../core/ui/kit.dart';
import '../core/ui/motion.dart';
import '../features/custom_nutrition/presentation/custom_nutrition_sheet.dart';
import '../features/health/presentation/reading_sheet.dart';
import '../features/plan/data/plan_providers.dart';
import '../features/plan/data/user_context.dart';
import '../features/plan/domain/plan_dates.dart';
import '../features/today/presentation/quick_sheet.dart';

/// All existing ways to log or ask the assistant from the central action.
Future<void> showSmartAddSheet(BuildContext context) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final router = GoRouter.of(context);
      void then(void Function() action) {
        Navigator.pop(sheetContext);
        action();
      }

      return SafeArea(
        child: SingleChildScrollView(
          key: const Key('smart-add-sheet'),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.smartAddTitle,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              Text(
                l10n.smartAddSubtitle,
                style: TextStyle(
                  fontSize: 15,
                  color: sheetContext.appColors.fg2,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.smartQuickSection,
                style: Theme.of(sheetContext).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Consumer(
                builder: (BuildContext context, WidgetRef ref, Widget? _) {
                  final plan = ref.watch(todayPlanProvider).asData?.value;
                  final user = ref.watch(userContextProvider);
                  final general = user != null && !user.eligible;
                  return QuickActions(
                    hasPlan: plan != null && !general,
                    host: context,
                    onChosen: then,
                  );
                },
              ),
              const SizedBox(height: 8),
              Text(
                l10n.smartSmartSection,
                style: Theme.of(sheetContext).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SmartTile(
                key: const Key('smart-custom-meal'),
                icon: Icons.restaurant_menu_rounded,
                title: AppLocalizations.of(sheetContext)
                    .customNutritionCustomMeal,
                hint: AppLocalizations.of(sheetContext)
                    .customNutritionLogOrSaveARecipe,
                onTap: () => then(
                  () => unawaited(
                    openCustomNutrition(
                      context,
                      date: isoDate(dateOnly(DateTime.now())),
                    ),
                  ),
                ),
              ),
              SmartTile(
                key: const Key('smart-custom-plan'),
                icon: Icons.edit_calendar_outlined,
                title: AppLocalizations.of(sheetContext)
                    .customNutritionCustomPlan,
                hint: AppLocalizations.of(sheetContext)
                    .customNutritionEnterOrImportASchedule,
                onTap: () => then(
                  () => unawaited(
                    openCustomNutrition(
                      context,
                      date: isoDate(dateOnly(DateTime.now())),
                      plan: true,
                    ),
                  ),
                ),
              ),
              SmartTile(
                key: const Key('smart-photo'),
                icon: Icons.photo_camera_rounded,
                title: l10n.smartPhotoTitle,
                hint: l10n.smartPhotoHint,
                onTap: () => then(() => unawaited(router.push('/vision'))),
              ),
              SmartTile(
                key: const Key('smart-scan'),
                icon: Icons.qr_code_scanner_rounded,
                title: l10n.smartScanTitle,
                hint: l10n.smartScanHint,
                onTap: () => then(() => unawaited(router.push('/scan'))),
              ),
              SmartTile(
                key: const Key('smart-voice'),
                icon: Icons.mic_rounded,
                title: l10n.smartVoiceTitle,
                hint: l10n.smartVoiceHint,
                onTap: () =>
                    then(() => unawaited(router.push('/assistant?listen=1'))),
              ),
              SmartTile(
                key: const Key('smart-ask'),
                icon: Icons.forum_rounded,
                title: l10n.smartAskTitle,
                hint: l10n.smartAskHint,
                onTap: () => then(() => unawaited(router.push('/assistant'))),
              ),
              SmartTile(
                key: const Key('smart-reading'),
                icon: Icons.monitor_heart_rounded,
                title: l10n.smartReadingTitle,
                hint: l10n.smartReadingHint,
                onTap: () => then(() => unawaited(showReadingSheet(context))),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// One large tile: icon, title and a one-line hint.
class SmartTile extends StatelessWidget {
  const SmartTile({
    required this.icon,
    required this.title,
    required this.hint,
    this.onTap,
    this.soon = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback? onTap;
  final bool soon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final enabled = !soon && onTap != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: AppCard(
          onTap: enabled ? onTap : null,
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: enabled ? colors.heroGradient : null,
                  color: enabled ? null : colors.surface3,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: enabled ? colors.onBrand : colors.fg3,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, color: colors.fg2),
                    ),
                  ],
                ),
              ),
              if (soon)
                StateBadge(label: l10n.smartSoon, color: colors.fg3)
              else
                Icon(Icons.chevron_right_rounded, color: colors.fg3),
            ],
          ),
        ),
      ),
    );
  }
}

/// The raised round button in the middle of the tab bar; hold for the camera.
class SmartAddButton extends StatelessWidget {
  const SmartAddButton({
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Semantics(
      button: true,
      label: l10n.smartAddLabel,
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      // As tall as a tab, so the bar keeps its height; the circle rises
      // above the bar's edge.
      child: GestureDetector(
        key: const Key('smart-add'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          height: 52,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: <Widget>[
              PositionedDirectional(
                top: -24,
                child: _Pulse(
                  animate: animationsEnabled(context),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: colors.heroGradient,
                      border: Border.all(color: colors.surface, width: 4),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: colors.shadow,
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: colors.onBrand,
                      size: 26,
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 6,
                child: Text(
                  l10n.smartAddLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: Color.lerp(colors.brand, colors.fg, 0.3),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A short scale-in when the button first shows; none with reduced motion.
class _Pulse extends StatelessWidget {
  const _Pulse({required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animate) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: child,
    );
  }
}
