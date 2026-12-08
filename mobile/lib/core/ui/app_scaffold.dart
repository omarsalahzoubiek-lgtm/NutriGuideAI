import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The same calm background on every route, including routes outside the tabs.
/// Explicit backgrounds (for example the camera) keep their own colour.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBar,
    this.body,
    this.backgroundColor,
    this.bottomNavigationBar,
    this.bottomSheet,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.persistentFooterButtons,
    this.resizeToAvoidBottomInset,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
  });

  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;
  final Widget? bottomSheet;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final List<Widget>? persistentFooterButtons;
  final bool? resizeToAvoidBottomInset;
  final bool extendBody;
  final bool extendBodyBehindAppBar;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final highContrast = MediaQuery.highContrastOf(context);
    final themed = backgroundColor == null || backgroundColor == colors.bg;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.bg,
        gradient: themed && !highContrast
            ? LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: <Color>[
                  Color.lerp(colors.bg, colors.brand, 0.055)!,
                  colors.bg,
                  Color.lerp(colors.bg, colors.signal, 0.035)!,
                ],
                stops: const <double>[0, 0.48, 1],
              )
            : null,
      ),
      child: Scaffold(
        appBar: appBar,
        body: body,
        backgroundColor: Colors.transparent,
        bottomNavigationBar: bottomNavigationBar,
        bottomSheet: bottomSheet,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
        persistentFooterButtons: persistentFooterButtons,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        extendBody: extendBody,
        extendBodyBehindAppBar: extendBodyBehindAppBar,
      ),
    );
  }
}
