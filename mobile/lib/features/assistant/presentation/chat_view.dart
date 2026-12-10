import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/emergency.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/motion.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/emoji.dart';
import '../../health/domain/reading.dart';
import '../../health/presentation/reading_labels.dart';
import '../../assistant/presentation/ai_consent_screen.dart';
import '../../plan/presentation/plan_format.dart';
import 'voice_controller.dart';

/// One meal on a card: a found meal or a swap option.
class ChatMealOption {
  const ChatMealOption({required this.mealId, required this.name, this.kcal});

  final int mealId;
  final String name;
  final int? kcal;
}

/// A card the assistant can show under a reply.
class ChatCardView {
  const ChatCardView({
    required this.type,
    this.title = '',
    this.suggestions = const <String>[],
    this.planItemId,
    this.mealId,
    this.meals = const <ChatMealOption>[],
    this.slot,
    this.barcode,
    this.found,
    this.grade,
    this.reasons = const <String>[],
    this.days,
    this.categoryCounts = const <String, int>{},
    this.bpMeanRounded,
    this.glucoseMeanRounded,
  });

  final String type;
  final String title;
  final List<String> suggestions;
  final int? planItemId;
  final int? mealId;

  /// Meals found by find_meals, or the swap options of propose_swap.
  final List<ChatMealOption> meals;
  final String? slot;
  final String? barcode;
  final bool? found;
  final String? grade;
  final List<String> reasons;
  final int? days;
  final Map<String, int> categoryCounts;
  final int? bpMeanRounded;
  final int? glucoseMeanRounded;

  ChatCardView withMeal(int mealId) => ChatCardView(
    type: type,
    title: title,
    suggestions: suggestions,
    planItemId: planItemId,
    mealId: mealId,
    meals: meals,
    slot: slot,
    barcode: barcode,
    found: found,
    grade: grade,
    reasons: reasons,
    days: days,
    categoryCounts: categoryCounts,
    bpMeanRounded: bpMeanRounded,
    glucoseMeanRounded: glucoseMeanRounded,
  );
}

/// One source chip.
class ChatSource {
  const ChatSource({
    required this.id,
    required this.title,
    required this.excerpt,
    this.url = '',
  });

  final String id;
  final String title;
  final String excerpt;
  final String url;
}

/// One bubble.
class ChatMessageView {
  const ChatMessageView({
    required this.role,
    required this.text,
    this.cards = const <ChatCardView>[],
    this.sources = const <ChatSource>[],
  });

  final String role;
  final String text;
  final List<ChatCardView> cards;
  final List<ChatSource> sources;
}

/// The chat surface. Tests pass the messages in; the route fills them from the API.
class AssistantChatView extends StatefulWidget {
  const AssistantChatView({
    required this.messages,
    required this.onSend,
    this.typing = false,
    this.initialTopic = '',
    this.showConsent = false,
    this.quotaReached = false,
    this.errorCode,
    this.onRetry,
    this.onStop,
    this.onSpeak,
    this.onStopSpeech,
    this.onAcceptConsent,
    this.onLater,
    this.onConfirm,
    this.onTranscribe,
    this.onRate,
    this.onHistory,
    this.onNewChat,
    this.voice,
    super.key,
  });

  final List<ChatMessageView> messages;
  final ValueChanged<String> onSend;
  final bool typing;
  final String initialTopic;
  final bool showConsent;
  final bool quotaReached;
  final String? errorCode;
  final VoidCallback? onRetry;
  final VoidCallback? onStop;
  final Future<void> Function(String text)? onSpeak;
  final VoidCallback? onStopSpeech;
  final VoidCallback? onAcceptConsent;
  final VoidCallback? onLater;

  /// Confirms a swap; true when the plan changed.
  final Future<bool> Function(ChatCardView card)? onConfirm;
  final Future<String?> Function()? onTranscribe;
  final ValueChanged<bool>? onRate;
  final VoidCallback? onHistory;
  final VoidCallback? onNewChat;
  final VoiceController? voice;

  @override
  State<AssistantChatView> createState() => _AssistantChatViewState();
}

class _AssistantChatViewState extends State<AssistantChatView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  /// Plan item ids whose swap was confirmed, and the ones being sent.
  final _confirmed = <int>{};
  final _sending = <int>{};
  bool? _rated;

  @override
  void initState() {
    super.initState();
    widget.voice?.addListener(_onVoice);
    _input.addListener(_onInput);
    final voice = widget.voice;
    if (voice != null && voice.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) voice.tap();
      });
    }
  }

  @override
  void didUpdateWidget(AssistantChatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.voice != oldWidget.voice) {
      oldWidget.voice?.removeListener(_onVoice);
      widget.voice?.addListener(_onVoice);
    }
    final hasNewText = widget.messages.isNotEmpty &&
        (oldWidget.messages.isEmpty ||
            oldWidget.messages.last.text != widget.messages.last.text);
    if (widget.messages.length != _lastCount ||
        widget.typing != oldWidget.typing ||
        (widget.typing && hasNewText)) {
      if (widget.messages.length != _lastCount) _rated = null;
      _lastCount = widget.messages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom());
    }
  }

  var _lastCount = 0;

  void _toBottom() {
    if (!mounted || !_scroll.hasClients) return;
    final end = _scroll.position.maxScrollExtent;
    if (animationsEnabled(context)) {
      unawaited(
        _scroll.animateTo(
          end,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        ),
      );
    } else {
      _scroll.jumpTo(end);
    }
  }

  void _onInput() => setState(() {});

  void _onVoice() {
    final text = widget.voice?.transcript;
    if (text != null && text.isNotEmpty && _input.text != text) {
      _input.text = text;
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.voice?.removeListener(_onVoice);
    _input.removeListener(_onInput);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _clock(Duration elapsed) {
    final seconds = elapsed.inSeconds.clamp(0, 60);
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '${seconds ~/ 60}:$rest';
  }

  void _send(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || widget.typing || trimmed.runes.length > 2000) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    widget.onSend(trimmed);
    _input.clear();
  }

  PreferredSizeWidget _appBar(BuildContext context, AppLocalizations l10n) {
    final colors = context.appColors;
    return AppBar(
      backgroundColor: colors.bg,
      foregroundColor: colors.fg,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      title: Row(
        children: <Widget>[
          const _Avatar(size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.assistantTitle,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AnimatedSwitcher(
                  duration: animationsEnabled(context)
                      ? const Duration(milliseconds: 200)
                      : Duration.zero,
                  child: Text(
                    widget.typing ? l10n.assistantTyping : l10n.assistantOnline,
                    key: ValueKey<bool>(widget.typing),
                    style: TextStyle(fontSize: 12, color: colors.brand),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: <Widget>[
        if (!widget.showConsent && widget.onNewChat != null)
          IconButton(
            key: const Key('assistant-new'),
            tooltip: l10n.assistantNewChat,
            onPressed: widget.messages.isEmpty || widget.typing
                ? null
                : widget.onNewChat,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        if (!widget.showConsent)
          IconButton(
            key: const Key('assistant-history'),
            tooltip: l10n.assistantHistory,
            onPressed: widget.typing ? null : widget.onHistory,
            icon: const Icon(Icons.history_rounded),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    if (widget.showConsent) {
      return AppScaffold(
        backgroundColor: colors.bg,
        appBar: _appBar(context, l10n),
        body: SafeArea(
          top: false,
          child: AiConsentScreen(
            onAccept: widget.onAcceptConsent ?? () {},
            onLater: widget.onLater ?? () {},
          ),
        ),
      );
    }
    final voice = widget.voice;
    if (voice != null && voice.showingRationale) {
      return _MicRationale(
        onContinue: voice.acceptRationale,
        onLater: voice.dismissRationale,
      );
    }
    final lastAssistant = widget.messages.lastIndexWhere(
      (ChatMessageView m) => m.role != 'user',
    );
    return AppScaffold(
      backgroundColor: colors.bg,
      appBar: _appBar(context, l10n),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                key: const Key('assistant-thread'),
                controller: _scroll,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: <Widget>[
                  if (widget.messages.isEmpty) _welcome(context, l10n),
                  for (final (index, message) in widget.messages.indexed)
                    _Appear(
                      key: ValueKey<String>('m-$index'),
                      child: _message(
                        context,
                        l10n,
                        message,
                        rate: index == lastAssistant && !widget.typing,
                        index: index,
                      ),
                    ),
                  if (widget.typing &&
                      (widget.messages.isEmpty ||
                          widget.messages.last.role == 'user'))
                    _Appear(
                      key: const ValueKey<String>('typing'),
                      child: _TypingBubble(label: l10n.assistantTyping),
                    ),
                  if (widget.errorCode != null && !widget.quotaReached)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _Notice(
                            key: const Key('assistant-error'),
                            text: _errorText(l10n),
                            color: colors.warn,
                          ),
                          if (widget.onRetry != null)
                            TextButton.icon(
                              key: const Key('assistant-retry'),
                              onPressed: widget.typing ? null : widget.onRetry,
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(l10n.serverCheckRetry),
                            ),
                        ],
                      ),
                    ),
                  if (widget.quotaReached)
                    _Notice(
                      key: const Key('assistant-quota'),
                      text: l10n.assistantQuota,
                      color: colors.warn,
                    ),
                ],
              ),
            ),
            if (voice != null && voice.denied)
              _Notice(
                key: const Key('assistant-mic-denied'),
                text: l10n.assistantMicDenied,
                color: colors.danger,
              ),
            if (voice != null && voice.error != null)
              _Notice(
                key: const Key('assistant-voice-error'),
                text: voice.error == 'voice_empty'
                    ? l10n.assistantVoiceEmpty
                    : l10n.assistantVoiceFailed,
                color: colors.warn,
              ),
            if (voice != null && voice.processing)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LinearProgressIndicator(
                  key: const Key('assistant-voice-processing'),
                  color: colors.brand,
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                l10n.assistantContextNotice,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: colors.fg2),
              ),
            ),
            _composer(context, l10n, voice),
          ],
        ),
      ),
    );
  }

  String _errorText(AppLocalizations l10n) => switch (widget.errorCode) {
    'NETWORK' => l10n.assistantNetworkError,
    'TIMEOUT' || 'AI_BUSY' => l10n.assistantTimeout,
    'AI_DISABLED' || 'AI_AGE_RESTRICTED' => l10n.assistantDisabled,
    'STOPPED' => l10n.assistantStopped,
    'VALIDATION_ERROR' => l10n.assistantTooLong,
    _ => l10n.assistantError,
  };

  Widget _welcome(BuildContext context, AppLocalizations l10n) {
    final colors = context.appColors;
    final suggestions = <(String, String)>[
      if (widget.initialTopic == 'current')
        ('fork-and-knife-with-plate', l10n.assistantChipCurrent),
      if (widget.initialTopic == 'next')
        ('fork-and-knife-with-plate', l10n.assistantChipNext),
      if (widget.initialTopic == 'general')
        ('salt', l10n.assistantChipSodium),
      ('fire', l10n.assistantChipKcal),
      if (widget.initialTopic != 'next')
        ('fork-and-knife-with-plate', l10n.assistantChipNext),
      ('drop-of-blood', l10n.assistantChipReading),
      if (widget.initialTopic != 'general')
        ('salt', l10n.assistantChipSodium),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        children: <Widget>[
          const _Avatar(size: 76),
          const SizedBox(height: 14),
          Text(
            l10n.assistantWelcome,
            key: const Key('assistant-welcome'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.assistantIntro,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.5, color: colors.fg2),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: <Widget>[
              ActionChip(
                key: const Key('assistant-action-meal'),
                avatar: const Icon(Icons.restaurant_rounded, size: 18),
                label: Text(l10n.assistantLogMeal),
                onPressed: () => unawaited(context.push('/log/meal')),
              ),
              ActionChip(
                key: const Key('assistant-action-water'),
                avatar: const Icon(Icons.water_drop_outlined, size: 18),
                label: Text(l10n.assistantLogWater),
                onPressed: () => unawaited(context.push('/today/water')),
              ),
              ActionChip(
                key: const Key('assistant-action-photo'),
                avatar: const Icon(Icons.photo_camera_outlined, size: 18),
                label: Text(l10n.assistantPhoto),
                onPressed: () => unawaited(context.push('/vision')),
              ),
              ActionChip(
                key: const Key('assistant-action-progress'),
                avatar: const Icon(Icons.insights_outlined, size: 18),
                label: Text(l10n.assistantProgress),
                onPressed: () => unawaited(context.push('/progress')),
              ),
              ActionChip(
                key: const Key('assistant-action-recipes'),
                avatar: const Icon(Icons.menu_book_outlined, size: 18),
                label: Text(l10n.assistantRecipes),
                onPressed: () => unawaited(context.push('/meals')),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final (emoji, text) in suggestions)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colors.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: widget.typing ? null : () => _send(text),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: <Widget>[
                          Emoji(emoji, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              text,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.north_west_rounded,
                            size: 18,
                            color: colors.fg3,
                            textDirection: Directionality.of(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _message(
    BuildContext context,
    AppLocalizations l10n,
    ChatMessageView message, {
    required bool rate,
    required int index,
  }) {
    final colors = context.appColors;
    final mine = message.role == 'user';
    final radius = BorderRadiusDirectional.only(
      topStart: const Radius.circular(18),
      topEnd: const Radius.circular(18),
      bottomStart: Radius.circular(mine ? 18 : 6),
      bottomEnd: Radius.circular(mine ? 6 : 18),
    );
    final bubble = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.8,
      ),
      child: Container(
        key: Key('bubble-${message.role}'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? colors.brand : colors.surface,
          borderRadius: radius,
          border: mine ? null : Border.all(color: colors.line),
        ),
        child: SelectableText(
          message.text,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: mine ? colors.onBrand : colors.fg,
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: <Widget>[
          if (mine)
            bubble
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const _Avatar(size: 28),
                const SizedBox(width: 8),
                Flexible(child: bubble),
              ],
            ),
          if (message.sources.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 36, top: 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final source in message.sources)
                    ActionChip(
                      key: Key('source-${source.id}'),
                      avatar: const Emoji('scroll', size: 16),
                      label: Text(
                        source.title,
                        style: const TextStyle(fontSize: 12),
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _showSource(context, l10n, source),
                    ),
                ],
              ),
            ),
          for (final card in message.cards)
            Padding(
              padding: EdgeInsetsDirectional.only(start: mine ? 0 : 36, top: 8),
              child: _card(context, l10n, card),
            ),
          if (!mine && message.text.trim().isNotEmpty &&
              widget.onSpeak != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 30),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    key: Key('assistant-speak-
        ],
      ),
    );
  }

  Widget _rating(BuildContext context, AppLocalizations l10n) {
    final colors = context.appColors;
    final rated = _rated;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 30, top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (rated != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Text(
                l10n.assistantThanks,
                key: const Key('assistant-rated'),
                style: TextStyle(fontSize: 12, color: colors.fg3),
              ),
            )
          else ...<Widget>[
            IconButton(
              key: const Key('assistant-up'),
              tooltip: l10n.assistantHelpful,
              iconSize: 18,
              color: colors.fg3,
              onPressed: () => _rate(true),
              icon: const Icon(Icons.thumb_up_alt_outlined),
            ),
            IconButton(
              key: const Key('assistant-down'),
              tooltip: l10n.assistantNotHelpful,
              iconSize: 18,
              color: colors.fg3,
              onPressed: () => _rate(false),
              icon: const Icon(Icons.thumb_down_alt_outlined),
            ),
          ],
        ],
      ),
    );
  }

  void _rate(bool up) {
    unawaited(HapticFeedback.lightImpact());
    widget.onRate?.call(up);
    setState(() => _rated = up);
  }

  void _showSource(
    BuildContext context,
    AppLocalizations l10n,
    ChatSource source,
  ) {
    final colors = context.appColors;
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        backgroundColor: colors.surface,
        builder: (BuildContext sheet) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Emoji('scroll', size: 22),
                      const SizedBox(width: 8),
                      Text(
                        l10n.assistantSources,
                        style: TextStyle(fontSize: 13, color: colors.fg3),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    source.title,
                    key: const Key('source-title'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    source.excerpt,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: colors.fg2,
                    ),
                  ),
                  if (source.url.startsWith('https://')) ...<Widget>[
                    const SizedBox(height: 8),
                    SelectableText(source.url),
                    TextButton.icon(
                      onPressed: () => unawaited(
                        Clipboard.setData(ClipboardData(text: source.url)),
                      ),
                      icon: const Icon(Icons.copy_rounded),
                      label: Text(l10n.assistantCopySource),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _composer(
    BuildContext context,
    AppLocalizations l10n,
    VoiceController? voice,
  ) {
    final colors = context.appColors;
    final recording = voice != null && voice.recording;
    final hasText = _input.text.trim().isNotEmpty;
    final mic = IconButton(
      key: const Key('assistant-mic'),
      tooltip: l10n.assistantMic,
      color: recording ? colors.danger : colors.fg2,
      onPressed: widget.typing
          ? null
          : voice != null
          ? () => voice.tap()
          : widget.onTranscribe == null
          ? null
          : () async {
              final text = await widget.onTranscribe!();
              if (text != null && text.isNotEmpty) {
                _input.text = text;
              }
            },
      icon: Icon(recording ? Icons.stop_rounded : Icons.mic_rounded),
    );
    return Container(
      decoration: BoxDecoration(
        color: colors.bg,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (recording)
            Padding(
              key: const Key('assistant-recording'),
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: <Widget>[
                  const _RecordingDot(),
                  const SizedBox(width: 8),
                  Text(
                    _clock(voice.elapsed),
                    key: const Key('assistant-timer'),
                    style: colors.numeric.copyWith(fontSize: 14),
                  ),
                  const Spacer(),
                  TextButton(
                    key: const Key('assistant-voice-cancel'),
                    onPressed: voice.cancel,
                    child: Text(l10n.assistantCancel),
                  ),
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: colors.line),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const Key('assistant-input'),
                          controller: _input,
                          minLines: 1,
                          maxLines: 5,
                          maxLength: 2000,
                          enabled: !widget.typing,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _send,
                          decoration: InputDecoration(
                            hintText: l10n.assistantHint,
                            counterText: '',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding:
                                const EdgeInsetsDirectional.fromSTEB(
                                  18,
                                  14,
                                  4,
                                  14,
                                ),
                          ),
                        ),
                      ),
                      mic,
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedScale(
                scale: hasText ? 1 : 0.88,
                duration: animationsEnabled(context)
                    ? const Duration(milliseconds: 160)
                    : Duration.zero,
                child: IconButton.filled(
                  key: const Key('assistant-send'),
                  tooltip: widget.typing
                      ? l10n.assistantStop
                      : l10n.assistantSend,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(52, 52),
                    backgroundColor: colors.brand,
                    foregroundColor: colors.onBrand,
                    disabledBackgroundColor: colors.surface2,
                  ),
                  onPressed: widget.typing
                      ? widget.onStop
                      : hasText
                      ? () => _send(_input.text)
                      : null,
                  icon: Icon(
                    widget.typing ? Icons.stop_rounded : Icons.send_rounded,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, AppLocalizations l10n, ChatCardView card) {
    final colors = context.appColors;
    switch (card.type) {
      case 'urgent':
        return _CardShell(
          key: const Key('card-urgent'),
          tint: colors.danger,
          emoji: 'warning',
          title: l10n.assistantUrgent,
          child: FilledButton.icon(
            key: const Key('card-urgent-call'),
            style: FilledButton.styleFrom(
              backgroundColor: colors.danger,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => dialEmergency(),
            icon: const Icon(Icons.call_rounded),
            label: Text(
              ambulanceActionLabel(arabic: l10n.localeName.startsWith('ar')),
            ),
          ),
        );
      case 'out_of_scope':
        return _CardShell(
          key: const Key('card-out'),
          tint: colors.fg3,
          emoji: 'light-bulb',
          title: l10n.assistantTryInstead,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final suggestion in card.suggestions)
                ActionChip(
                  label: Text(suggestion),
                  onPressed: widget.typing ? null : () => _send(suggestion),
                ),
            ],
          ),
        );
      case 'meal_list':
        return _CardShell(
          key: const Key('card-meals'),
          tint: colors.brand,
          emoji: 'fork-and-knife-with-plate',
          title: card.title.isEmpty ? l10n.assistantMealsTitle : card.title,
          child: card.meals.isEmpty
              ? Text(l10n.assistantNoMeals, style: TextStyle(color: colors.fg2))
              : Column(
                  children: <Widget>[
                    for (final meal in card.meals)
                      _MealRow(
                        key: Key('card-meal-${meal.mealId}'),
                        meal: meal,
                        trailing: Icon(
                          Icons.chevron_left_rounded,
                          color: colors.fg3,
                          textDirection: TextDirection.ltr,
                        ),
                        onTap: () => context.push('/meals/${meal.mealId}'),
                      ),
                  ],
                ),
        );
      case 'swap_proposal':
        return _swapCard(context, l10n, card);
      case 'log_proposal':
        return _CardShell(
          key: const Key('card-log-proposal'),
          tint: colors.brand,
          emoji: 'memo',
          title: l10n.assistantLogProposal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.assistantLogNotSaved,
                style: TextStyle(color: colors.fg2),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                key: const Key('card-log-open'),
                onPressed: widget.typing
                    ? null
                    : () => unawaited(context.push('/log/meal')),
                icon: const Icon(Icons.restaurant_rounded),
                label: Text(l10n.assistantLogMeal),
              ),
            ],
          ),
        );
      case 'product':
        return _CardShell(
          key: const Key('card-product'),
          tint: colors.brand,
          emoji: 'package',
          title: l10n.assistantProductTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (card.found == false)
                Text(l10n.assistantProductMissing)
              else ...<Widget>[
                if (card.grade != null)
                  Text(
                    '${l10n.assistantProductGrade}: ${card.grade}',
                    key: const Key('assistant-product-grade'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                for (final reason in card.reasons.take(3))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(reason, style: TextStyle(color: colors.fg2)),
                  ),
              ],
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('card-product-scan'),
                onPressed: () => unawaited(context.push('/scan')),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(l10n.assistantProductScan),
              ),
            ],
          ),
        );
      case 'readings':
        return _CardShell(
          key: const Key('card-readings'),
          tint: colors.brand,
          emoji: 'bar-chart',
          title: l10n.assistantReadingsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (card.days != null)
                Text(
                  '${l10n.assistantReadingsPeriod} ${card.days}',
                  style: TextStyle(color: colors.fg2),
                ),
              if (card.bpMeanRounded != null)
                Text(
                  '${l10n.assistantReadingBp}: ${card.bpMeanRounded}',
                  key: const Key('assistant-bp-average'),
                ),
              if (card.glucoseMeanRounded != null)
                Text(
                  '${l10n.assistantReadingGlucose}: ${card.glucoseMeanRounded}',
                  key: const Key('assistant-glucose-average'),
                ),
              for (final entry in card.categoryCounts.entries)
                Builder(
                  builder: (BuildContext context) {
                    final category = ReadingCategory.values.where(
                      (category) => category.wire == entry.key,
                    ).firstOrNull;
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${category == null ? entry.key : categoryLabel(l10n, category)}: ${entry.value}',
                      ),
                    );
                  },
                ),
              const SizedBox(height: 8),
              Text(
                l10n.assistantReadingsCaution,
                style: TextStyle(fontSize: 12, color: colors.fg2),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('card-readings-open'),
                onPressed: () => unawaited(context.push('/health')),
                icon: const Icon(Icons.monitor_heart_outlined),
                label: Text(l10n.assistantReadingsOpen),
              ),
            ],
          ),
        );
    }
    return const SizedBox.shrink();
  }

  Widget _swapCard(
    BuildContext context,
    AppLocalizations l10n,
    ChatCardView card,
  ) {
    final colors = context.appColors;
    final item = card.planItemId ?? 0;
    final done = _confirmed.contains(item);
    final busy = _sending.contains(item);
    Future<void> confirm(ChatCardView chosen) async {
      final onConfirm = widget.onConfirm;
      if (onConfirm == null || busy || widget.typing) return;
      setState(() => _sending.add(item));
      final ok = await onConfirm(chosen);
      if (!mounted) return;
      if (ok) unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _sending.remove(item);
        if (ok) _confirmed.add(item);
      });
    }

    final Widget body;
    if (done) {
      body = Row(
        children: <Widget>[
          Icon(Icons.check_circle_rounded, color: colors.ok),
          const SizedBox(width: 8),
          Text(
            l10n.assistantSwapDone,
            style: TextStyle(color: colors.ok, fontWeight: FontWeight.w600),
          ),
        ],
      );
    } else if (card.meals.isNotEmpty) {
      body = Column(
        children: <Widget>[
          for (final meal in card.meals)
            _MealRow(
              key: Key('card-swap-option-${meal.mealId}'),
              meal: meal,
              trailing: TextButton(
                key: meal == card.meals.first
                    ? const Key('card-swap-confirm')
                    : null,
                onPressed: busy || item == 0 || widget.typing
                    ? null
                    : () => unawaited(confirm(card.withMeal(meal.mealId))),
                child: Text(l10n.assistantConfirm),
              ),
            ),
        ],
      );
    } else if (card.mealId != null && item != 0) {
      body = Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FilledButton(
          key: const Key('card-swap-confirm'),
          onPressed: busy || widget.typing
              ? null
              : () => unawaited(confirm(card)),
          child: Text(l10n.assistantConfirm),
        ),
      );
    } else {
      body = Text(l10n.assistantNoOptions, style: TextStyle(color: colors.fg2));
    }
    return _CardShell(
      key: const Key('card-swap'),
      tint: colors.kcal,
      emoji: 'shallow-pan-of-food',
      title: card.title.isEmpty ? l10n.assistantSwapPick : card.title,
      child: AnimatedSwitcher(
        duration: animationsEnabled(context)
            ? const Duration(milliseconds: 220)
            : Duration.zero,
        child: KeyedSubtree(key: ValueKey<bool>(done), child: body),
      ),
    );
  }
}

/// The assistant's round avatar on the brand gradient.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: colors.heroGradient,
      ),
      alignment: Alignment.center,
      child: Emoji('seedling', size: size * 0.55),
    );
  }
}

/// Fades a new message in and lifts it 12 px; no motion with reduced motion.
class _Appear extends StatelessWidget {
  const _Appear({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animationsEnabled(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Three dots that rise in turn while the reply streams.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble({required this.label});

  final String label;

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (animationsEnabled(context)) {
      if (!_controller.isAnimating) unawaited(_controller.repeat());
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: Padding(
        key: const Key('assistant-typing'),
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            const _Avatar(size: 28),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.line),
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(18),
                  topEnd: Radius.circular(18),
                  bottomEnd: Radius.circular(18),
                  bottomStart: Radius.circular(6),
                ),
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (var i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.5),
                          child: Transform.translate(
                            offset: Offset(0, -4 * _bounce(i)),
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color.lerp(
                                  colors.fg3,
                                  colors.brand,
                                  _bounce(i),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _bounce(int index) {
    final t = (_controller.value - index * 0.18) % 1;
    return t < 0.4 ? (t < 0.2 ? t / 0.2 : (0.4 - t) / 0.2) : 0;
  }
}

/// A pulsing red dot while the microphone records.
class _RecordingDot extends StatelessWidget {
  const _RecordingDot();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.danger),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.color, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 13)),
    );
  }
}

/// A tinted card under a reply: emoji, title, content.
class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.tint,
    required this.emoji,
    required this.title,
    required this.child,
    super.key,
  });

  final Color tint;
  final String emoji;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(tint.withValues(alpha: 0.08), colors.surface),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tint.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Emoji(emoji, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.meal,
    required this.trailing,
    this.onTap,
    super.key,
  });

  final ChatMealOption meal;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final kcal = meal.kcal;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        meal.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (kcal != null)
                        Text(
                          l10n.mealKcal(formatWhole(context, kcal)),
                          style: TextStyle(fontSize: 12, color: colors.fg2),
                        ),
                    ],
                  ),
                ),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MicRationale extends StatelessWidget {
  const _MicRationale({required this.onContinue, required this.onLater});

  final Future<void> Function() onContinue;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return AppScaffold(
      key: const Key('assistant-mic-rationale'),
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Spacer(),
              Center(
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: colors.heroGradient,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.mic_rounded,
                    size: 64,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.assistantMicWhyTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.assistantMicWhyBody,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: colors.fg2),
              ),
              const Spacer(),
              FilledButton(
                key: const Key('assistant-mic-continue'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => onContinue(),
                child: Text(l10n.cameraAllow),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const Key('assistant-mic-later'),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: onLater,
                child: Text(l10n.aiConsentLater),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 + '{index}'),
                    tooltip: l10n.assistantSpeak,
                    iconSize: 19,
                    color: colors.fg3,
                    onPressed: () => unawaited(widget.onSpeak!(message.text)),
                    icon: const Icon(Icons.volume_up_outlined),
                  ),
                  if (widget.onStopSpeech != null)
                    IconButton(
                      key: Key('assistant-speech-stop-
        ],
      ),
    );
  }

  Widget _rating(BuildContext context, AppLocalizations l10n) {
    final colors = context.appColors;
    final rated = _rated;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 30, top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (rated != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Text(
                l10n.assistantThanks,
                key: const Key('assistant-rated'),
                style: TextStyle(fontSize: 12, color: colors.fg3),
              ),
            )
          else ...<Widget>[
            IconButton(
              key: const Key('assistant-up'),
              tooltip: l10n.assistantHelpful,
              iconSize: 18,
              color: colors.fg3,
              onPressed: () => _rate(true),
              icon: const Icon(Icons.thumb_up_alt_outlined),
            ),
            IconButton(
              key: const Key('assistant-down'),
              tooltip: l10n.assistantNotHelpful,
              iconSize: 18,
              color: colors.fg3,
              onPressed: () => _rate(false),
              icon: const Icon(Icons.thumb_down_alt_outlined),
            ),
          ],
        ],
      ),
    );
  }

  void _rate(bool up) {
    unawaited(HapticFeedback.lightImpact());
    widget.onRate?.call(up);
    setState(() => _rated = up);
  }

  void _showSource(
    BuildContext context,
    AppLocalizations l10n,
    ChatSource source,
  ) {
    final colors = context.appColors;
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        backgroundColor: colors.surface,
        builder: (BuildContext sheet) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Emoji('scroll', size: 22),
                      const SizedBox(width: 8),
                      Text(
                        l10n.assistantSources,
                        style: TextStyle(fontSize: 13, color: colors.fg3),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    source.title,
                    key: const Key('source-title'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    source.excerpt,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: colors.fg2,
                    ),
                  ),
                  if (source.url.startsWith('https://')) ...<Widget>[
                    const SizedBox(height: 8),
                    SelectableText(source.url),
                    TextButton.icon(
                      onPressed: () => unawaited(
                        Clipboard.setData(ClipboardData(text: source.url)),
                      ),
                      icon: const Icon(Icons.copy_rounded),
                      label: Text(l10n.assistantCopySource),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _composer(
    BuildContext context,
    AppLocalizations l10n,
    VoiceController? voice,
  ) {
    final colors = context.appColors;
    final recording = voice != null && voice.recording;
    final hasText = _input.text.trim().isNotEmpty;
    final mic = IconButton(
      key: const Key('assistant-mic'),
      tooltip: l10n.assistantMic,
      color: recording ? colors.danger : colors.fg2,
      onPressed: widget.typing
          ? null
          : voice != null
          ? () => voice.tap()
          : widget.onTranscribe == null
          ? null
          : () async {
              final text = await widget.onTranscribe!();
              if (text != null && text.isNotEmpty) {
                _input.text = text;
              }
            },
      icon: Icon(recording ? Icons.stop_rounded : Icons.mic_rounded),
    );
    return Container(
      decoration: BoxDecoration(
        color: colors.bg,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (recording)
            Padding(
              key: const Key('assistant-recording'),
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: <Widget>[
                  const _RecordingDot(),
                  const SizedBox(width: 8),
                  Text(
                    _clock(voice.elapsed),
                    key: const Key('assistant-timer'),
                    style: colors.numeric.copyWith(fontSize: 14),
                  ),
                  const Spacer(),
                  TextButton(
                    key: const Key('assistant-voice-cancel'),
                    onPressed: voice.cancel,
                    child: Text(l10n.assistantCancel),
                  ),
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: colors.line),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const Key('assistant-input'),
                          controller: _input,
                          minLines: 1,
                          maxLines: 5,
                          maxLength: 2000,
                          enabled: !widget.typing,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _send,
                          decoration: InputDecoration(
                            hintText: l10n.assistantHint,
                            counterText: '',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding:
                                const EdgeInsetsDirectional.fromSTEB(
                                  18,
                                  14,
                                  4,
                                  14,
                                ),
                          ),
                        ),
                      ),
                      mic,
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedScale(
                scale: hasText ? 1 : 0.88,
                duration: animationsEnabled(context)
                    ? const Duration(milliseconds: 160)
                    : Duration.zero,
                child: IconButton.filled(
                  key: const Key('assistant-send'),
                  tooltip: widget.typing
                      ? l10n.assistantStop
                      : l10n.assistantSend,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(52, 52),
                    backgroundColor: colors.brand,
                    foregroundColor: colors.onBrand,
                    disabledBackgroundColor: colors.surface2,
                  ),
                  onPressed: widget.typing
                      ? widget.onStop
                      : hasText
                      ? () => _send(_input.text)
                      : null,
                  icon: Icon(
                    widget.typing ? Icons.stop_rounded : Icons.send_rounded,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, AppLocalizations l10n, ChatCardView card) {
    final colors = context.appColors;
    switch (card.type) {
      case 'urgent':
        return _CardShell(
          key: const Key('card-urgent'),
          tint: colors.danger,
          emoji: 'warning',
          title: l10n.assistantUrgent,
          child: FilledButton.icon(
            key: const Key('card-urgent-call'),
            style: FilledButton.styleFrom(
              backgroundColor: colors.danger,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => dialEmergency(),
            icon: const Icon(Icons.call_rounded),
            label: Text(
              ambulanceActionLabel(arabic: l10n.localeName.startsWith('ar')),
            ),
          ),
        );
      case 'out_of_scope':
        return _CardShell(
          key: const Key('card-out'),
          tint: colors.fg3,
          emoji: 'light-bulb',
          title: l10n.assistantTryInstead,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final suggestion in card.suggestions)
                ActionChip(
                  label: Text(suggestion),
                  onPressed: widget.typing ? null : () => _send(suggestion),
                ),
            ],
          ),
        );
      case 'meal_list':
        return _CardShell(
          key: const Key('card-meals'),
          tint: colors.brand,
          emoji: 'fork-and-knife-with-plate',
          title: card.title.isEmpty ? l10n.assistantMealsTitle : card.title,
          child: card.meals.isEmpty
              ? Text(l10n.assistantNoMeals, style: TextStyle(color: colors.fg2))
              : Column(
                  children: <Widget>[
                    for (final meal in card.meals)
                      _MealRow(
                        key: Key('card-meal-${meal.mealId}'),
                        meal: meal,
                        trailing: Icon(
                          Icons.chevron_left_rounded,
                          color: colors.fg3,
                          textDirection: TextDirection.ltr,
                        ),
                        onTap: () => context.push('/meals/${meal.mealId}'),
                      ),
                  ],
                ),
        );
      case 'swap_proposal':
        return _swapCard(context, l10n, card);
      case 'log_proposal':
        return _CardShell(
          key: const Key('card-log-proposal'),
          tint: colors.brand,
          emoji: 'memo',
          title: l10n.assistantLogProposal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.assistantLogNotSaved,
                style: TextStyle(color: colors.fg2),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                key: const Key('card-log-open'),
                onPressed: widget.typing
                    ? null
                    : () => unawaited(context.push('/log/meal')),
                icon: const Icon(Icons.restaurant_rounded),
                label: Text(l10n.assistantLogMeal),
              ),
            ],
          ),
        );
      case 'product':
        return _CardShell(
          key: const Key('card-product'),
          tint: colors.brand,
          emoji: 'package',
          title: l10n.assistantProductTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (card.found == false)
                Text(l10n.assistantProductMissing)
              else ...<Widget>[
                if (card.grade != null)
                  Text(
                    '${l10n.assistantProductGrade}: ${card.grade}',
                    key: const Key('assistant-product-grade'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                for (final reason in card.reasons.take(3))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(reason, style: TextStyle(color: colors.fg2)),
                  ),
              ],
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('card-product-scan'),
                onPressed: () => unawaited(context.push('/scan')),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(l10n.assistantProductScan),
              ),
            ],
          ),
        );
      case 'readings':
        return _CardShell(
          key: const Key('card-readings'),
          tint: colors.brand,
          emoji: 'bar-chart',
          title: l10n.assistantReadingsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (card.days != null)
                Text(
                  '${l10n.assistantReadingsPeriod} ${card.days}',
                  style: TextStyle(color: colors.fg2),
                ),
              if (card.bpMeanRounded != null)
                Text(
                  '${l10n.assistantReadingBp}: ${card.bpMeanRounded}',
                  key: const Key('assistant-bp-average'),
                ),
              if (card.glucoseMeanRounded != null)
                Text(
                  '${l10n.assistantReadingGlucose}: ${card.glucoseMeanRounded}',
                  key: const Key('assistant-glucose-average'),
                ),
              for (final entry in card.categoryCounts.entries)
                Builder(
                  builder: (BuildContext context) {
                    final category = ReadingCategory.values.where(
                      (category) => category.wire == entry.key,
                    ).firstOrNull;
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${category == null ? entry.key : categoryLabel(l10n, category)}: ${entry.value}',
                      ),
                    );
                  },
                ),
              const SizedBox(height: 8),
              Text(
                l10n.assistantReadingsCaution,
                style: TextStyle(fontSize: 12, color: colors.fg2),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('card-readings-open'),
                onPressed: () => unawaited(context.push('/health')),
                icon: const Icon(Icons.monitor_heart_outlined),
                label: Text(l10n.assistantReadingsOpen),
              ),
            ],
          ),
        );
    }
    return const SizedBox.shrink();
  }

  Widget _swapCard(
    BuildContext context,
    AppLocalizations l10n,
    ChatCardView card,
  ) {
    final colors = context.appColors;
    final item = card.planItemId ?? 0;
    final done = _confirmed.contains(item);
    final busy = _sending.contains(item);
    Future<void> confirm(ChatCardView chosen) async {
      final onConfirm = widget.onConfirm;
      if (onConfirm == null || busy || widget.typing) return;
      setState(() => _sending.add(item));
      final ok = await onConfirm(chosen);
      if (!mounted) return;
      if (ok) unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _sending.remove(item);
        if (ok) _confirmed.add(item);
      });
    }

    final Widget body;
    if (done) {
      body = Row(
        children: <Widget>[
          Icon(Icons.check_circle_rounded, color: colors.ok),
          const SizedBox(width: 8),
          Text(
            l10n.assistantSwapDone,
            style: TextStyle(color: colors.ok, fontWeight: FontWeight.w600),
          ),
        ],
      );
    } else if (card.meals.isNotEmpty) {
      body = Column(
        children: <Widget>[
          for (final meal in card.meals)
            _MealRow(
              key: Key('card-swap-option-${meal.mealId}'),
              meal: meal,
              trailing: TextButton(
                key: meal == card.meals.first
                    ? const Key('card-swap-confirm')
                    : null,
                onPressed: busy || item == 0 || widget.typing
                    ? null
                    : () => unawaited(confirm(card.withMeal(meal.mealId))),
                child: Text(l10n.assistantConfirm),
              ),
            ),
        ],
      );
    } else if (card.mealId != null && item != 0) {
      body = Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FilledButton(
          key: const Key('card-swap-confirm'),
          onPressed: busy || widget.typing
              ? null
              : () => unawaited(confirm(card)),
          child: Text(l10n.assistantConfirm),
        ),
      );
    } else {
      body = Text(l10n.assistantNoOptions, style: TextStyle(color: colors.fg2));
    }
    return _CardShell(
      key: const Key('card-swap'),
      tint: colors.kcal,
      emoji: 'shallow-pan-of-food',
      title: card.title.isEmpty ? l10n.assistantSwapPick : card.title,
      child: AnimatedSwitcher(
        duration: animationsEnabled(context)
            ? const Duration(milliseconds: 220)
            : Duration.zero,
        child: KeyedSubtree(key: ValueKey<bool>(done), child: body),
      ),
    );
  }
}

/// The assistant's round avatar on the brand gradient.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: colors.heroGradient,
      ),
      alignment: Alignment.center,
      child: Emoji('seedling', size: size * 0.55),
    );
  }
}

/// Fades a new message in and lifts it 12 px; no motion with reduced motion.
class _Appear extends StatelessWidget {
  const _Appear({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animationsEnabled(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Three dots that rise in turn while the reply streams.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble({required this.label});

  final String label;

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (animationsEnabled(context)) {
      if (!_controller.isAnimating) unawaited(_controller.repeat());
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: Padding(
        key: const Key('assistant-typing'),
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            const _Avatar(size: 28),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.line),
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(18),
                  topEnd: Radius.circular(18),
                  bottomEnd: Radius.circular(18),
                  bottomStart: Radius.circular(6),
                ),
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (var i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.5),
                          child: Transform.translate(
                            offset: Offset(0, -4 * _bounce(i)),
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color.lerp(
                                  colors.fg3,
                                  colors.brand,
                                  _bounce(i),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _bounce(int index) {
    final t = (_controller.value - index * 0.18) % 1;
    return t < 0.4 ? (t < 0.2 ? t / 0.2 : (0.4 - t) / 0.2) : 0;
  }
}

/// A pulsing red dot while the microphone records.
class _RecordingDot extends StatelessWidget {
  const _RecordingDot();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.danger),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.color, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 13)),
    );
  }
}

/// A tinted card under a reply: emoji, title, content.
class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.tint,
    required this.emoji,
    required this.title,
    required this.child,
    super.key,
  });

  final Color tint;
  final String emoji;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(tint.withValues(alpha: 0.08), colors.surface),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tint.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Emoji(emoji, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.meal,
    required this.trailing,
    this.onTap,
    super.key,
  });

  final ChatMealOption meal;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final kcal = meal.kcal;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        meal.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (kcal != null)
                        Text(
                          l10n.mealKcal(formatWhole(context, kcal)),
                          style: TextStyle(fontSize: 12, color: colors.fg2),
                        ),
                    ],
                  ),
                ),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MicRationale extends StatelessWidget {
  const _MicRationale({required this.onContinue, required this.onLater});

  final Future<void> Function() onContinue;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return AppScaffold(
      key: const Key('assistant-mic-rationale'),
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Spacer(),
              Center(
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: colors.heroGradient,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.mic_rounded,
                    size: 64,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.assistantMicWhyTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.assistantMicWhyBody,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: colors.fg2),
              ),
              const Spacer(),
              FilledButton(
                key: const Key('assistant-mic-continue'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => onContinue(),
                child: Text(l10n.cameraAllow),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const Key('assistant-mic-later'),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: onLater,
                child: Text(l10n.aiConsentLater),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 + '{index}'),
                      tooltip: l10n.assistantSpeechStop,
                      iconSize: 19,
                      color: colors.fg3,
                      onPressed: widget.onStopSpeech,
                      icon: const Icon(Icons.stop_circle_outlined),
                    ),
                ],
              ),
            ),
          if (rate) _rating(context, l10n),
        ],
      ),
    );
  }

  Widget _rating(BuildContext context, AppLocalizations l10n) {
    final colors = context.appColors;
    final rated = _rated;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 30, top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (rated != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Text(
                l10n.assistantThanks,
                key: const Key('assistant-rated'),
                style: TextStyle(fontSize: 12, color: colors.fg3),
              ),
            )
          else ...<Widget>[
            IconButton(
              key: const Key('assistant-up'),
              tooltip: l10n.assistantHelpful,
              iconSize: 18,
              color: colors.fg3,
              onPressed: () => _rate(true),
              icon: const Icon(Icons.thumb_up_alt_outlined),
            ),
            IconButton(
              key: const Key('assistant-down'),
              tooltip: l10n.assistantNotHelpful,
              iconSize: 18,
              color: colors.fg3,
              onPressed: () => _rate(false),
              icon: const Icon(Icons.thumb_down_alt_outlined),
            ),
          ],
        ],
      ),
    );
  }

  void _rate(bool up) {
    unawaited(HapticFeedback.lightImpact());
    widget.onRate?.call(up);
    setState(() => _rated = up);
  }

  void _showSource(
    BuildContext context,
    AppLocalizations l10n,
    ChatSource source,
  ) {
    final colors = context.appColors;
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        backgroundColor: colors.surface,
        builder: (BuildContext sheet) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Emoji('scroll', size: 22),
                      const SizedBox(width: 8),
                      Text(
                        l10n.assistantSources,
                        style: TextStyle(fontSize: 13, color: colors.fg3),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    source.title,
                    key: const Key('source-title'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    source.excerpt,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: colors.fg2,
                    ),
                  ),
                  if (source.url.startsWith('https://')) ...<Widget>[
                    const SizedBox(height: 8),
                    SelectableText(source.url),
                    TextButton.icon(
                      onPressed: () => unawaited(
                        Clipboard.setData(ClipboardData(text: source.url)),
                      ),
                      icon: const Icon(Icons.copy_rounded),
                      label: Text(l10n.assistantCopySource),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _composer(
    BuildContext context,
    AppLocalizations l10n,
    VoiceController? voice,
  ) {
    final colors = context.appColors;
    final recording = voice != null && voice.recording;
    final hasText = _input.text.trim().isNotEmpty;
    final mic = IconButton(
      key: const Key('assistant-mic'),
      tooltip: l10n.assistantMic,
      color: recording ? colors.danger : colors.fg2,
      onPressed: widget.typing
          ? null
          : voice != null
          ? () => voice.tap()
          : widget.onTranscribe == null
          ? null
          : () async {
              final text = await widget.onTranscribe!();
              if (text != null && text.isNotEmpty) {
                _input.text = text;
              }
            },
      icon: Icon(recording ? Icons.stop_rounded : Icons.mic_rounded),
    );
    return Container(
      decoration: BoxDecoration(
        color: colors.bg,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (recording)
            Padding(
              key: const Key('assistant-recording'),
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: <Widget>[
                  const _RecordingDot(),
                  const SizedBox(width: 8),
                  Text(
                    _clock(voice.elapsed),
                    key: const Key('assistant-timer'),
                    style: colors.numeric.copyWith(fontSize: 14),
                  ),
                  const Spacer(),
                  TextButton(
                    key: const Key('assistant-voice-cancel'),
                    onPressed: voice.cancel,
                    child: Text(l10n.assistantCancel),
                  ),
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: colors.line),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const Key('assistant-input'),
                          controller: _input,
                          minLines: 1,
                          maxLines: 5,
                          maxLength: 2000,
                          enabled: !widget.typing,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _send,
                          decoration: InputDecoration(
                            hintText: l10n.assistantHint,
                            counterText: '',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding:
                                const EdgeInsetsDirectional.fromSTEB(
                                  18,
                                  14,
                                  4,
                                  14,
                                ),
                          ),
                        ),
                      ),
                      mic,
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedScale(
                scale: hasText ? 1 : 0.88,
                duration: animationsEnabled(context)
                    ? const Duration(milliseconds: 160)
                    : Duration.zero,
                child: IconButton.filled(
                  key: const Key('assistant-send'),
                  tooltip: widget.typing
                      ? l10n.assistantStop
                      : l10n.assistantSend,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(52, 52),
                    backgroundColor: colors.brand,
                    foregroundColor: colors.onBrand,
                    disabledBackgroundColor: colors.surface2,
                  ),
                  onPressed: widget.typing
                      ? widget.onStop
                      : hasText
                      ? () => _send(_input.text)
                      : null,
                  icon: Icon(
                    widget.typing ? Icons.stop_rounded : Icons.send_rounded,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, AppLocalizations l10n, ChatCardView card) {
    final colors = context.appColors;
    switch (card.type) {
      case 'urgent':
        return _CardShell(
          key: const Key('card-urgent'),
          tint: colors.danger,
          emoji: 'warning',
          title: l10n.assistantUrgent,
          child: FilledButton.icon(
            key: const Key('card-urgent-call'),
            style: FilledButton.styleFrom(
              backgroundColor: colors.danger,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => dialEmergency(),
            icon: const Icon(Icons.call_rounded),
            label: Text(
              ambulanceActionLabel(arabic: l10n.localeName.startsWith('ar')),
            ),
          ),
        );
      case 'out_of_scope':
        return _CardShell(
          key: const Key('card-out'),
          tint: colors.fg3,
          emoji: 'light-bulb',
          title: l10n.assistantTryInstead,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final suggestion in card.suggestions)
                ActionChip(
                  label: Text(suggestion),
                  onPressed: widget.typing ? null : () => _send(suggestion),
                ),
            ],
          ),
        );
      case 'meal_list':
        return _CardShell(
          key: const Key('card-meals'),
          tint: colors.brand,
          emoji: 'fork-and-knife-with-plate',
          title: card.title.isEmpty ? l10n.assistantMealsTitle : card.title,
          child: card.meals.isEmpty
              ? Text(l10n.assistantNoMeals, style: TextStyle(color: colors.fg2))
              : Column(
                  children: <Widget>[
                    for (final meal in card.meals)
                      _MealRow(
                        key: Key('card-meal-${meal.mealId}'),
                        meal: meal,
                        trailing: Icon(
                          Icons.chevron_left_rounded,
                          color: colors.fg3,
                          textDirection: TextDirection.ltr,
                        ),
                        onTap: () => context.push('/meals/${meal.mealId}'),
                      ),
                  ],
                ),
        );
      case 'swap_proposal':
        return _swapCard(context, l10n, card);
      case 'log_proposal':
        return _CardShell(
          key: const Key('card-log-proposal'),
          tint: colors.brand,
          emoji: 'memo',
          title: l10n.assistantLogProposal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.assistantLogNotSaved,
                style: TextStyle(color: colors.fg2),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                key: const Key('card-log-open'),
                onPressed: widget.typing
                    ? null
                    : () => unawaited(context.push('/log/meal')),
                icon: const Icon(Icons.restaurant_rounded),
                label: Text(l10n.assistantLogMeal),
              ),
            ],
          ),
        );
      case 'product':
        return _CardShell(
          key: const Key('card-product'),
          tint: colors.brand,
          emoji: 'package',
          title: l10n.assistantProductTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (card.found == false)
                Text(l10n.assistantProductMissing)
              else ...<Widget>[
                if (card.grade != null)
                  Text(
                    '${l10n.assistantProductGrade}: ${card.grade}',
                    key: const Key('assistant-product-grade'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                for (final reason in card.reasons.take(3))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(reason, style: TextStyle(color: colors.fg2)),
                  ),
              ],
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('card-product-scan'),
                onPressed: () => unawaited(context.push('/scan')),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(l10n.assistantProductScan),
              ),
            ],
          ),
        );
      case 'readings':
        return _CardShell(
          key: const Key('card-readings'),
          tint: colors.brand,
          emoji: 'bar-chart',
          title: l10n.assistantReadingsTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (card.days != null)
                Text(
                  '${l10n.assistantReadingsPeriod} ${card.days}',
                  style: TextStyle(color: colors.fg2),
                ),
              if (card.bpMeanRounded != null)
                Text(
                  '${l10n.assistantReadingBp}: ${card.bpMeanRounded}',
                  key: const Key('assistant-bp-average'),
                ),
              if (card.glucoseMeanRounded != null)
                Text(
                  '${l10n.assistantReadingGlucose}: ${card.glucoseMeanRounded}',
                  key: const Key('assistant-glucose-average'),
                ),
              for (final entry in card.categoryCounts.entries)
                Builder(
                  builder: (BuildContext context) {
                    final category = ReadingCategory.values.where(
                      (category) => category.wire == entry.key,
                    ).firstOrNull;
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${category == null ? entry.key : categoryLabel(l10n, category)}: ${entry.value}',
                      ),
                    );
                  },
                ),
              const SizedBox(height: 8),
              Text(
                l10n.assistantReadingsCaution,
                style: TextStyle(fontSize: 12, color: colors.fg2),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('card-readings-open'),
                onPressed: () => unawaited(context.push('/health')),
                icon: const Icon(Icons.monitor_heart_outlined),
                label: Text(l10n.assistantReadingsOpen),
              ),
            ],
          ),
        );
    }
    return const SizedBox.shrink();
  }

  Widget _swapCard(
    BuildContext context,
    AppLocalizations l10n,
    ChatCardView card,
  ) {
    final colors = context.appColors;
    final item = card.planItemId ?? 0;
    final done = _confirmed.contains(item);
    final busy = _sending.contains(item);
    Future<void> confirm(ChatCardView chosen) async {
      final onConfirm = widget.onConfirm;
      if (onConfirm == null || busy || widget.typing) return;
      setState(() => _sending.add(item));
      final ok = await onConfirm(chosen);
      if (!mounted) return;
      if (ok) unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _sending.remove(item);
        if (ok) _confirmed.add(item);
      });
    }

    final Widget body;
    if (done) {
      body = Row(
        children: <Widget>[
          Icon(Icons.check_circle_rounded, color: colors.ok),
          const SizedBox(width: 8),
          Text(
            l10n.assistantSwapDone,
            style: TextStyle(color: colors.ok, fontWeight: FontWeight.w600),
          ),
        ],
      );
    } else if (card.meals.isNotEmpty) {
      body = Column(
        children: <Widget>[
          for (final meal in card.meals)
            _MealRow(
              key: Key('card-swap-option-${meal.mealId}'),
              meal: meal,
              trailing: TextButton(
                key: meal == card.meals.first
                    ? const Key('card-swap-confirm')
                    : null,
                onPressed: busy || item == 0 || widget.typing
                    ? null
                    : () => unawaited(confirm(card.withMeal(meal.mealId))),
                child: Text(l10n.assistantConfirm),
              ),
            ),
        ],
      );
    } else if (card.mealId != null && item != 0) {
      body = Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FilledButton(
          key: const Key('card-swap-confirm'),
          onPressed: busy || widget.typing
              ? null
              : () => unawaited(confirm(card)),
          child: Text(l10n.assistantConfirm),
        ),
      );
    } else {
      body = Text(l10n.assistantNoOptions, style: TextStyle(color: colors.fg2));
    }
    return _CardShell(
      key: const Key('card-swap'),
      tint: colors.kcal,
      emoji: 'shallow-pan-of-food',
      title: card.title.isEmpty ? l10n.assistantSwapPick : card.title,
      child: AnimatedSwitcher(
        duration: animationsEnabled(context)
            ? const Duration(milliseconds: 220)
            : Duration.zero,
        child: KeyedSubtree(key: ValueKey<bool>(done), child: body),
      ),
    );
  }
}

/// The assistant's round avatar on the brand gradient.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: colors.heroGradient,
      ),
      alignment: Alignment.center,
      child: Emoji('seedling', size: size * 0.55),
    );
  }
}

/// Fades a new message in and lifts it 12 px; no motion with reduced motion.
class _Appear extends StatelessWidget {
  const _Appear({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animationsEnabled(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Three dots that rise in turn while the reply streams.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble({required this.label});

  final String label;

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (animationsEnabled(context)) {
      if (!_controller.isAnimating) unawaited(_controller.repeat());
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: Padding(
        key: const Key('assistant-typing'),
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            const _Avatar(size: 28),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.line),
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(18),
                  topEnd: Radius.circular(18),
                  bottomEnd: Radius.circular(18),
                  bottomStart: Radius.circular(6),
                ),
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (var i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.5),
                          child: Transform.translate(
                            offset: Offset(0, -4 * _bounce(i)),
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color.lerp(
                                  colors.fg3,
                                  colors.brand,
                                  _bounce(i),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _bounce(int index) {
    final t = (_controller.value - index * 0.18) % 1;
    return t < 0.4 ? (t < 0.2 ? t / 0.2 : (0.4 - t) / 0.2) : 0;
  }
}

/// A pulsing red dot while the microphone records.
class _RecordingDot extends StatelessWidget {
  const _RecordingDot();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.danger),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.color, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 13)),
    );
  }
}

/// A tinted card under a reply: emoji, title, content.
class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.tint,
    required this.emoji,
    required this.title,
    required this.child,
    super.key,
  });

  final Color tint;
  final String emoji;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(tint.withValues(alpha: 0.08), colors.surface),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tint.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Emoji(emoji, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.meal,
    required this.trailing,
    this.onTap,
    super.key,
  });

  final ChatMealOption meal;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final kcal = meal.kcal;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        meal.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (kcal != null)
                        Text(
                          l10n.mealKcal(formatWhole(context, kcal)),
                          style: TextStyle(fontSize: 12, color: colors.fg2),
                        ),
                    ],
                  ),
                ),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MicRationale extends StatelessWidget {
  const _MicRationale({required this.onContinue, required this.onLater});

  final Future<void> Function() onContinue;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return AppScaffold(
      key: const Key('assistant-mic-rationale'),
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Spacer(),
              Center(
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: colors.heroGradient,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.mic_rounded,
                    size: 64,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.assistantMicWhyTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.assistantMicWhyBody,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: colors.fg2),
              ),
              const Spacer(),
              FilledButton(
                key: const Key('assistant-mic-continue'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => onContinue(),
                child: Text(l10n.cameraAllow),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const Key('assistant-mic-later'),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: onLater,
                child: Text(l10n.aiConsentLater),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
