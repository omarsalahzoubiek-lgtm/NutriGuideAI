import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/motion.dart';
import '../core/ui/app_scaffold.dart';
import '../core/ui/glass.dart';
import 'smart_add.dart';
import 'tab_swipe.dart';

/// Four tabs around the «إضافة ذكية» button, in the prototype's floating
/// bar (P2h). Water is opened from its card on Today.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final items = <NavTab>[
      NavTab(
        l10n.tabToday,
        Icons.wb_sunny_outlined,
        Icons.wb_sunny_rounded,
        'tab-today',
      ),
      NavTab(
        l10n.tabPlan,
        Icons.calendar_month_outlined,
        Icons.calendar_month_rounded,
        'tab-plan',
      ),
      NavTab(
        l10n.tabProgress,
        Icons.insights_outlined,
        Icons.insights_rounded,
        'tab-progress',
      ),
      NavTab(
        l10n.tabMe,
        Icons.person_outline_rounded,
        Icons.person_rounded,
        'tab-me',
      ),
    ];
    return PopScope(
      key: const Key('app-shell'),
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          return;
        }
        navigationShell.goBranch(0);
      },
      // The bar sits below the content, not over it, so it never hides the
      // last card or a floating button.
      child: AppScaffold(
        backgroundColor: colors.bg,
        body: TabSwipe(
          index: navigationShell.currentIndex,
          count: items.length,
          onSwipe: navigationShell.goBranch,
          child: navigationShell,
        ),
        bottomNavigationBar: FloatingNavBar(
          tabs: items,
          center: SmartAddButton(
            onTap: () => unawaited(showSmartAddSheet(context)),
            onLongPress: () => unawaited(context.push('/vision')),
          ),
          index: navigationShell.currentIndex,
          onSelect: (int index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
        ),
      ),
    );
  }
}

class NavTab {
  const NavTab(this.label, this.icon, this.selectedIcon, this.keyName);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String keyName;
}

/// `.nav`: a floating rounded bar; a tinted pill slides behind the selected
/// tab; its icon turns filled with a small bounce. No motion with reduced
/// motion. A [center] widget takes the middle slot between the tabs.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    required this.tabs,
    required this.index,
    required this.onSelect,
    this.center,
    super.key,
  });

  final List<NavTab> tabs;
  final int index;
  final ValueChanged<int> onSelect;
  final Widget? center;

  /// The slot of the centre widget; the tabs after it move one slot along.
  int get _centerAt => tabs.length ~/ 2;

  int _slotOf(int tab) => center != null && tab >= _centerAt ? tab + 1 : tab;

  static const double radius = 28;
  static const double margin = 12;
  static const double inner = 6;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final animate = animationsEnabled(context);
    final slide = animate ? const Duration(milliseconds: 250) : Duration.zero;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(margin, 4, margin, margin),
        child: DecoratedBox(
          key: const Key('floating-nav'),
          decoration: softGlassSurfaceDecoration(colors, radius: radius),
          child: Padding(
            padding: const EdgeInsets.all(inner),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final slots = tabs.length + (center == null ? 0 : 1);
                final width = constraints.maxWidth / slots;
                return Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    AnimatedPositionedDirectional(
                      key: const Key('nav-pill'),
                      duration: slide,
                      curve: Curves.easeOutCubic,
                      start: width * _slotOf(index),
                      top: 0,
                      bottom: 0,
                      width: width,
                      child: DecoratedBox(
                        decoration: softGlassSelectionDecoration(
                          colors,
                          radius: radius - inner,
                        ),
                      ),
                    ),
                    Row(
                      children: <Widget>[
                        for (final (i, tab) in tabs.indexed) ...<Widget>[
                          if (center != null && i == _centerAt)
                            Expanded(child: center!),
                          Expanded(
                            child: _NavButton(
                              tab: tab,
                              selected: i == index,
                              animate: animate,
                              onTap: () {
                                if (i != index) {
                                  unawaited(HapticFeedback.selectionClick());
                                }
                                onSelect(i);
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.tab,
    required this.selected,
    required this.animate,
    required this.onTap,
  });

  final NavTab tab;
  final bool selected;
  final bool animate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final color = selected ? colors.brand : colors.fg3;
    final icon = Icon(
      selected ? tab.selectedIcon : tab.icon,
      color: color,
      size: 24,
    );
    return Semantics(
      selected: selected,
      button: true,
      label: tab.label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: Key(tab.keyName),
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          FloatingNavBar.radius - FloatingNavBar.inner,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (selected && animate)
                  // `pop`: 0.6 -> 1.15 -> 1 when the tab becomes selected.
                  TweenAnimationBuilder<double>(
                    key: ValueKey<String>('pop-${tab.keyName}'),
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 350),
                    builder: (BuildContext context, double t, Widget? child) {
                      final scale = t < 0.6
                          ? 0.6 + (1.15 - 0.6) * (t / 0.6)
                          : 1.15 - 0.15 * ((t - 0.6) / 0.4);
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: icon,
                  )
                else
                  icon,
                const SizedBox(height: 2),
                AnimatedDefaultTextStyle(
                  duration: animate
                      ? const Duration(milliseconds: 200)
                      : Duration.zero,
                  // Keep the app font: a bare TextStyle here would replace
                  // the inherited one and fall back to the system font.
                  style: DefaultTextStyle.of(context).style.copyWith(
                    fontSize: 11,
                    height: 1.2,
                    // 11 px labels need 4.5:1 (WCAG AA): a deeper tone than
                    // the icon, on the pill and on the bar.
                    color: selected
                        ? Color.lerp(colors.brand, colors.fg, 0.35)
                        : colors.fg2,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
