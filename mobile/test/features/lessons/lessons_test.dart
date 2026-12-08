import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/core/theme/app_theme.dart';
import 'package:nutriguide/features/lessons/data/lessons_api.dart';
import 'package:nutriguide/features/lessons/domain/lesson.dart';
import 'package:nutriguide/features/lessons/presentation/lesson_screen.dart';
import 'package:nutriguide/features/lessons/presentation/lesson_today_card.dart';

import '../../support/pump_screen.dart';

Lesson _lesson({bool done = false}) => Lesson(
  id: 'htn_hidden_salt',
  track: 'HYPERTENSION',
  title: 'الملح الذي لا تراه',
  cards: const <LessonCard>[
    LessonCard(text: 'بطاقة أولى', icon: 'salt'),
    LessonCard(text: 'بطاقة ثانية', icon: 'clipboard'),
    LessonCard(text: 'بطاقة ثالثة', icon: 'magnifying-glass-tilted-left'),
  ],
  takeaway: 'الخلاصة هنا',
  quiz: const LessonQuiz(
    question: 'كم غرام ملح؟',
    options: <String>['أقل من 5 غرام', 'أقل من 10 غرام', 'أقل من 2 غرام'],
    correct: 0,
    explain: 'أقل من 2 غرام صوديوم تساوي أقل من 5 غرام ملح.',
  ),
  task: LessonTask(type: LessonTaskType.sodiumUnder, maxMg: 2000, done: done),
  sourceName: 'WHO guideline on sodium intake (2012)',
  sourceUrl: 'https://www.who.int/',
  completed: false,
);

class _FakeLessonsApi extends LessonsApi {
  _FakeLessonsApi() : super(Dio());

  final answers = <int?>[];
  int todayCalls = 0;
  bool unavailable = false;

  @override
  Future<LessonToday> today() async {
    todayCalls += 1;
    if (unavailable) {
      throw StateError('unavailable');
    }
    return LessonToday(reason: 'NEXT', lesson: _lesson());
  }

  @override
  Future<LessonToday> progress(String id, {int? quizAnswer}) async {
    answers.add(quizAnswer);
    return LessonToday(reason: 'TODAY', lesson: _lesson());
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  LessonToday? today, {
  _FakeLessonsApi? api,
  bool useApi = false,
  Size size = const Size(320, 640),
  Locale locale = const Locale('ar'),
  ThemeData? theme,
}) async {
  await pumpScreen(
    tester,
    screen,
    logicalSize: size,
    locale: locale,
    theme: theme,
    overrides: [
      if (!useApi) lessonTodayProvider.overrideWith((ref) async => today),
      lessonsApiProvider.overrideWithValue(api ?? _FakeLessonsApi()),
    ],
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('stories move forward and back, and the quiz gates the task', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const LessonScreen(),
      LessonToday(reason: 'NEXT', lesson: _lesson()),
    );
    expect(find.text('بطاقة أولى'), findsOneWidget);
    expect(find.byKey(const Key('lesson-source')), findsOneWidget);

    await tester.tap(find.byKey(const Key('lesson-next')));
    await tester.pumpAndSettle();
    expect(find.text('بطاقة ثانية'), findsOneWidget);

    // In Arabic the start side (back) is the right half.
    await tester.tapAt(const Offset(300, 300));
    await tester.pumpAndSettle();
    expect(find.text('بطاقة أولى'), findsOneWidget);

    for (var step = 0; step < 4; step++) {
      await tester.tap(find.byKey(const Key('lesson-next')));
      await tester.pumpAndSettle();
    }
    expect(find.text('كم غرام ملح؟'), findsOneWidget);
    final next = tester.widget<FilledButton>(
      find.byKey(const Key('lesson-next')),
    );
    expect(next.onPressed, isNull);
  });

  testWidgets('a right answer explains at once and is saved once', (
    WidgetTester tester,
  ) async {
    final api = _FakeLessonsApi();
    await _pump(
      tester,
      const LessonScreen(),
      LessonToday(reason: 'NEXT', lesson: _lesson()),
      api: api,
    );
    for (var step = 0; step < 4; step++) {
      await tester.tap(find.byKey(const Key('lesson-next')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('lesson-option-0')));
    await tester.pumpAndSettle();

    expect(find.text('إجابة صحيحة'), findsOneWidget);
    expect(find.byKey(const Key('lesson-explain')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lesson-option-1')));
    await tester.pumpAndSettle();
    expect(api.answers, <int?>[0]);

    await tester.tap(find.byKey(const Key('lesson-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lesson-task')), findsOneWidget);
    expect(find.textContaining('5\u2069 غ'), findsOneWidget);
  });

  testWidgets('a wrong answer says the lesson comes back', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const LessonScreen(),
      LessonToday(reason: 'NEXT', lesson: _lesson()),
    );
    for (var step = 0; step < 4; step++) {
      await tester.tap(find.byKey(const Key('lesson-next')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('lesson-option-2')));
    await tester.pumpAndSettle();
    expect(find.textContaining('سيعود الدرس بعد 3 أيام'), findsOneWidget);
  });

  testWidgets('no lesson left shows the all-done message', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const LessonScreen(),
      const LessonToday(reason: 'ALL_DONE'),
    );
    expect(find.byKey(const Key('lesson-all-done')), findsOneWidget);
    expect(find.byKey(const Key('lesson-load-failed')), findsNothing);
    expect(find.byKey(const Key('lesson-retry')), findsNothing);
  });

  testWidgets('a failed load can retry without claiming all lessons are done', (
    WidgetTester tester,
  ) async {
    final api = _FakeLessonsApi()..unavailable = true;
    await _pump(tester, const LessonScreen(), null, api: api, useApi: true);
    expect(api.todayCalls, 1);
    expect(find.byKey(const Key('lesson-load-failed')), findsOneWidget);
    expect(find.byKey(const Key('lesson-all-done')), findsNothing);
    expect(find.byKey(const Key('lesson-close')), findsOneWidget);

    api.unavailable = false;
    await tester.tap(find.byKey(const Key('lesson-retry')));
    await tester.pumpAndSettle();
    expect(api.todayCalls, 2);
    expect(find.text('بطاقة أولى'), findsOneWidget);
    expect(find.byKey(const Key('lesson-load-failed')), findsNothing);
    expect(find.byKey(const Key('lesson-retry')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Today card shows the task, then the success mark', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const Scaffold(body: LessonTodayCard()),
      LessonToday(reason: 'NEXT', lesson: _lesson()),
    );
    expect(find.text('مهمة اليوم'), findsOneWidget);
    expect(find.textContaining('5\u2069 غ'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
  });

  testWidgets('the Today card turns into a success mark when done', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const Scaffold(body: LessonTodayCard()),
      LessonToday(reason: 'TODAY', lesson: _lesson(done: true)),
    );
    expect(find.text('أنجزت مهمة اليوم'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });

  testWidgets('the Today card is hidden offline', (WidgetTester tester) async {
    await _pump(tester, const Scaffold(body: LessonTodayCard()), null);
    expect(find.byKey(const Key('lesson-today')), findsNothing);
  });

  testWidgets('English and dark mode lay out without overflow', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const LessonScreen(),
      LessonToday(reason: 'REVIEW', lesson: _lesson()),
      locale: const Locale('en'),
      theme: AppTheme.dark(),
    );
    expect(find.text('Review'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
