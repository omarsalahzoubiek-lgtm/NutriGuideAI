import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/app/shell.dart';
import 'package:nutriguide/core/theme/app_theme.dart';

void main() {
  for (final dark in <bool>[false, true]) {
    for (final rtl in <bool>[false, true]) {
      testWidgets('glass navigation at 320x640 (dark=$dark, RTL=$rtl)', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final labels = rtl
            ? <String>['اليوم', 'الخطة', 'التقدم', 'حسابي']
            : <String>['Today', 'Plan', 'Progress', 'Account'];
        final tabs = <NavTab>[
          for (var i = 0; i < labels.length; i++)
            NavTab(labels[i], Icons.circle_outlined, Icons.circle, 'glass-$i'),
        ];
        var selected = 0;
        var addCount = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                disableAnimations: true,
              ),
              child: Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: Scaffold(
                  body: const SizedBox.expand(key: Key('glass-body')),
                  bottomNavigationBar: StatefulBuilder(
                    builder: (context, setState) => FloatingNavBar(
                      tabs: tabs,
                      index: selected,
                      onSelect: (index) => setState(() => selected = index),
                      center: IconButton(
                        key: const Key('glass-add'),
                        tooltip: rtl ? 'إضافة' : 'Add',
                        onPressed: () => addCount++,
                        icon: const Icon(Icons.add),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bar = find.byKey(const Key('floating-nav'));
        final decoration = tester.widget<DecoratedBox>(bar).decoration;
        expect((decoration as BoxDecoration).gradient, isA<LinearGradient>());
        expect(
          tester.getRect(find.byKey(const Key('glass-body'))).bottom,
          lessThanOrEqualTo(tester.getRect(bar).top),
        );
        for (final label in labels) {
          expect(find.text(label), findsOneWidget);
        }
        await tester.tap(find.byKey(const Key('glass-3')));
        await tester.pumpAndSettle();
        expect(selected, 3);
        expect(
          tester.getCenter(find.byKey(const Key('nav-pill'))).dx,
          closeTo(tester.getCenter(find.byKey(const Key('glass-3'))).dx, 1),
        );
        await tester.tap(find.byKey(const Key('glass-add')));
        expect(addCount, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
