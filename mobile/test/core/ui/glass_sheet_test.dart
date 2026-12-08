import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/core/theme/app_theme.dart';
import 'package:nutriguide/core/ui/app_scaffold.dart';
import 'package:nutriguide/core/ui/glass.dart';
import 'package:nutriguide/core/ui/motion.dart';

void main() {
  for (final dark in <bool>[false, true]) {
    for (final locale in <String>['ar', 'en']) {
      testWidgets(
        'glass sheet scrolls and closes at 320x640 $locale dark=$dark',
        (tester) async {
          tester.view.physicalSize = const Size(320, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.dark() : AppTheme.light(),
              locale: Locale(locale),
              supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: AppScaffold(
                body: Builder(
                  builder: (context) => Center(
                    child: FilledButton(
                      key: const Key('open-glass-sheet'),
                      onPressed: () => showAppSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder: (context) => ListView(
                          key: const Key('glass-sheet-scroll'),
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(16),
                          children: <Widget>[
                            for (var i = 0; i < 20; i++)
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  locale == 'ar'
                                      ? 'تفاصيل اختيارك $i'
                                      : 'Your selection $i',
                                ),
                              ),
                            FilledButton(
                              key: const Key('close-glass-sheet'),
                              onPressed: () => Navigator.pop(context),
                              child: Text(
                                MaterialLocalizations.of(context)
                                    .closeButtonLabel,
                              ),
                            ),
                          ],
                        ),
                      ),
                      child: Text(locale == 'ar' ? 'التفاصيل' : 'Details'),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.byKey(const Key('open-glass-sheet')));
          await tester.pumpAndSettle();
          expect(find.byType(BackdropFilter), findsOneWidget);
          final close = find.byKey(const Key('close-glass-sheet'));
          await tester.scrollUntilVisible(
            close,
            250,
            scrollable: find.byType(Scrollable),
          );
          await tester.pumpAndSettle();
          expect(close.hitTestable(), findsOneWidget);
          await tester.tap(close);
          await tester.pumpAndSettle();
          expect(find.byType(GlassPanel), findsNothing);
          expect(
            find.byKey(const Key('open-glass-sheet')).hitTestable(),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final highContrast in <bool>[false, true]) {
    testWidgets(
      'glass keeps an opaque fallback for accessibility highContrast=$highContrast',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: MediaQuery(
              data: MediaQueryData(
                highContrast: highContrast,
                disableAnimations: !highContrast,
              ),
              child: const AppScaffold(
                body: GlassPanel(child: Text('Readable content')),
              ),
            ),
          ),
        );
        expect(find.byType(BackdropFilter), findsNothing);
        expect(find.text('Readable content'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
