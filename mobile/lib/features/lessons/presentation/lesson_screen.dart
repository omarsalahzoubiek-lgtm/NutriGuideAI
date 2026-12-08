import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/emoji.dart';
import '../../../core/ui/kit.dart';
import '../data/lessons_api.dart';
import '../domain/lesson.dart';
import 'lesson_format.dart';

/// The lesson of the day in a stories layout: a segmented progress bar, the
/// cards, the takeaway, a quiz explained at once, the task, and the source.
class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final today = ref.watch(lessonTodayProvider);
    // value keeps the last lesson while a saved answer reloads it, so the
    // stories keep their page.
    final lesson = today.value?.lesson;
    final Widget content;
    if (lesson != null) {
      content = _Stories(
        lesson: lesson,
        review: today.value?.reason == 'REVIEW',
      );
    } else if (today.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (today.value?.reason == 'ALL_DONE') {
      content = _Message(
        text: l10n.lessonAllDone,
        messageKey: const Key('lesson-all-done'),
      );
    } else {
      content = _Message(
        text: l10n.failureServiceUnavailable,
        messageKey: const Key('lesson-load-failed'),
        onRetry: () => ref.invalidate(lessonTodayProvider),
      );
    }
    return AppScaffold(
      key: const Key('lesson-screen'),
      backgroundColor: colors.bg,
      body: SafeArea(child: content),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.messageKey, this.onRetry});

  final String text;
  final Key messageKey;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: <Widget>[
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: IconButton(
            key: const Key('lesson-close'),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(text, key: messageKey, textAlign: TextAlign.center),
                  if (onRetry != null) ...<Widget>[
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('lesson-retry'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: onRetry,
                      child: Text(l10n.serverCheckRetry),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Stories extends ConsumerStatefulWidget {
  const _Stories({required this.lesson, required this.review});

  final Lesson lesson;
  final bool review;

  @override
  ConsumerState<_Stories> createState() => _StoriesState();
}

class _StoriesState extends ConsumerState<_Stories> {
  final _pages = PageController();
  var _page = 0;
  int? _answer;
  var _saved = false;

  Lesson get _lesson => widget.lesson;
  int get _count => lessonPageCount(_lesson);
  int get _quizPage => _lesson.cards.length + 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (page < 0 || page >= _count) {
      return;
    }
    // The quiz has to be answered before the task.
    if (page > _quizPage && _answer == null) {
      return;
    }
    unawaited(
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      ),
    );
  }

  Future<void> _save({int? answer}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(lessonProgressProvider)(_lesson.id, quizAnswer: answer);
      _saved = true;
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.lessonSaveFailed)));
    }
  }

  void _choose(int index) {
    if (_answer != null) {
      return;
    }
    setState(() => _answer = index);
    unawaited(_save(answer: index));
  }

  Future<void> _finish() async {
    if (!_saved) {
      await _save(answer: _answer);
    }
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final pages = <Widget>[
      for (final card in _lesson.cards)
        _Page(emoji: card.icon, title: _lesson.title, text: card.text),
      _Page(
        emoji: 'light-bulb',
        title: l10n.lessonTakeaway,
        text: _lesson.takeaway,
      ),
      _QuizPage(quiz: _lesson.quiz, answer: _answer, onChoose: _choose),
      _TaskPage(task: _lesson.task),
    ];
    final last = _page == _count - 1;
    final blocked = _page == _quizPage && _answer == null;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 0),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  key: const Key('lesson-progress'),
                  children: <Widget>[
                    for (var index = 0; index < _count; index++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: index <= _page ? colors.brand : colors.line,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('lesson-close'),
                icon: const Icon(Icons.close_rounded),
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
        if (widget.review)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Chip(label: Text(l10n.lessonReview)),
          ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            // Tap the end side for the next page, the start side to go back.
            // Only on the story cards: the quiz and the task have buttons.
            onTapUp: (TapUpDetails details) {
              if (_page >= _quizPage) {
                return;
              }
              final width = context.size?.width ?? 1;
              final endSide = rtl
                  ? details.localPosition.dx < width / 2
                  : details.localPosition.dx > width / 2;
              _go(_page + (endSide ? 1 : -1));
            },
            child: PageView(
              key: const Key('lesson-pages'),
              controller: _pages,
              physics: blocked
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              onPageChanged: (int page) => setState(() => _page = page),
              children: pages,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: FilledButton(
            key: const Key('lesson-next'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
            onPressed: blocked
                ? null
                : (last ? () => unawaited(_finish()) : () => _go(_page + 1)),
            child: Text(last ? l10n.lessonFinish : l10n.lessonNext),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            '${l10n.lessonSource(_lesson.sourceName)} · ${l10n.lessonDraft}',
            key: const Key('lesson-source'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.fg2),
          ),
        ),
      ],
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.emoji, required this.title, required this.text});

  final String emoji;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: <Widget>[
          const SizedBox(height: 24),
          Emoji(emoji, size: 96),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: colors.fg3),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizPage extends StatelessWidget {
  const _QuizPage({
    required this.quiz,
    required this.answer,
    required this.onChoose,
  });

  final LessonQuiz quiz;
  final int? answer;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final chosen = answer;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Center(child: Emoji('face-with-monocle', size: 72)),
          const SizedBox(height: 12),
          Text(
            l10n.lessonQuiz,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.fg3),
          ),
          const SizedBox(height: 8),
          Text(
            quiz.question,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          for (var index = 0; index < quiz.options.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                key: Key('lesson-option-$index'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 52),
                  backgroundColor: chosen == null
                      ? null
                      : (index == quiz.correct
                            ? colors.brand.withValues(alpha: 0.18)
                            : (index == chosen
                                  ? colors.warn.withValues(alpha: 0.18)
                                  : null)),
                ),
                onPressed: chosen == null ? () => onChoose(index) : null,
                child: Text(quiz.options[index]),
              ),
            ),
          if (chosen != null) ...<Widget>[
            const SizedBox(height: 8),
            AppCard(
              key: const Key('lesson-explain'),
              tint: chosen == quiz.correct ? colors.brand : colors.warn,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    chosen == quiz.correct
                        ? l10n.lessonQuizRight
                        : l10n.lessonQuizWrong,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(quiz.explain),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TaskPage extends StatelessWidget {
  const _TaskPage({required this.task});

  final LessonTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: <Widget>[
          const SizedBox(height: 24),
          Emoji(task.done ? 'check-mark-button' : 'bullseye', size: 96),
          const SizedBox(height: 24),
          Text(
            l10n.lessonTask,
            style: TextStyle(fontSize: 14, color: colors.fg3),
          ),
          const SizedBox(height: 12),
          Text(
            lessonTaskText(l10n, task),
            key: const Key('lesson-task'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text(
            task.done ? l10n.lessonTaskDone : l10n.lessonTaskPending,
            key: const Key('lesson-task-state'),
            textAlign: TextAlign.center,
            style: TextStyle(color: task.done ? colors.brand2 : colors.fg2),
          ),
        ],
      ),
    );
  }
}
