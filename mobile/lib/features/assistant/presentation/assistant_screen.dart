import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/app_failure.dart';
import '../../../core/network/dio_provider.dart';
import '../../plan/data/plan_providers.dart';
import '../../plan/domain/plan.dart';
import '../data/assistant_api.dart';
import '../data/assistant_history_store.dart';
import '../data/record_voice_capture.dart';
import '../data/sse.dart';
import '../data/voice_capture.dart';
import 'chat_view.dart';
import 'history_view.dart';
import 'voice_controller.dart';

const assistantConsentKey = 'ai_consent_accepted';
const assistantMicRationaleKey = 'ng.mic.rationale_seen';
const _assistantSpeech = MethodChannel('nutriguide/tts');

/// Chat, consent and the on-device history.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({this.api, this.capture, super.key});

  final AssistantApi? api;
  final VoiceCapture? capture;

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _messages = <ChatMessageView>[];
  var _ready = false;
  var _consent = false;
  var _accepting = false;
  String? _error;
  String? _failedQuestion;
  var _partial = '';
  CancelToken? _request;
  var _typing = false;
  var _quota = false;
  var _history = false;
  var _conversations = <ConversationSummary>[];
  int? _conversationId;
  VoiceController? _voice;
  var _listen = false;
  var _listenStarted = false;
  var _initialTopic = '';
  var _chatRevision = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final params = GoRouterState.of(context).uri.queryParameters;
    _listen = params['listen'] == '1';
    _initialTopic = params['topic'] ?? '';
  }

  @override
  void dispose() {
    _request?.cancel();
    _voice?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _voice = VoiceController(
      capture: widget.capture ?? RecordVoiceCapture(),
      rationaleSeen: prefs.getBool(assistantMicRationaleKey) ?? false,
      onRationaleAccepted: () => unawaited(_rememberMic()),
      transcribe: (VoiceClip clip) async {
        final bytes = await File(clip.path).readAsBytes();
        final api = widget.api ?? AssistantApi(ref.read(dioProvider));
        return api.transcribe(bytes, seconds: clip.seconds);
      },
    );
    // Server consent is authoritative and tied to the selected provider.
    var consent = false;
    try {
      final response = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>('/api/v1/ai/status');
      consent =
          response.data?['consent_at'] != null &&
          response.data?['enabled'] == true &&
          response.data?['age_ok'] == true;
    } on Object {
      // Require explicit consent on failure before sending anything.
    }
    if (!mounted) return;
    setState(() {
      _consent = consent;
      _ready = true;
    });
    await _refreshHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeListen();
    });
  }

  AssistantHistoryStore get _store => ref.read(assistantHistoryStoreProvider);

  Future<void> _refreshHistory() async {
    try {
      final conversations = await _store.conversations();
      if (mounted) setState(() => _conversations = conversations);
    } on Object {
      // History is a convenience; the chat still works without it.
    }
  }

  Future<void> _open(int id) async {
    final messages = await _store.messages(id);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _stopSpeech();
    }
    if (!mounted) return;
    setState(() {
      _conversationId = id;
      _chatRevision++;
      _error = null;
      _failedQuestion = null;
      _quota = false;
      _messages
        ..clear()
        ..addAll(messages);
      _history = false;
    });
  }

  Future<void> _rememberMic() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(assistantMicRationaleKey, true);
  }

  void _maybeListen() {
    final voice = _voice;
    if (voice == null || !_listen || !_consent || _listenStarted) return;
    _listenStarted = true;
    unawaited(voice.tap());
  }

  Future<void> _accept() async {
    if (_accepting) return;
    _accepting = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      await ref.read(dioProvider).post<void>(
        '/api/v1/ai/consent',
        options: Options(
          headers: <String, String>{'X-AI-Consent-Version': '2'},
        ),
      );
      await prefs.setBool(assistantConsentKey, true);
      if (mounted) setState(() => _consent = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybeListen();
      });
    } on DioException catch (error) {
      final failure = mapDioException(await decodeStreamFailure(error));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              assistantConsentFailureMessage(
                AppLocalizations.of(context),
                failure,
              ),
            ),
            duration: const Duration(seconds: 6),
          ),
        );
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).assistantError)),
        );
      }
    } finally {
      _accepting = false;
    }
  }

  Future<void> _send(String text, {bool retry = false}) async {
    if (!_ready || !_consent || _typing || text.trim().isEmpty) return;
    if (text.runes.length > 2000) {
      setState(() => _error = 'VALIDATION_ERROR');
      return;
    }
    final question = ChatMessageView(role: 'user', text: text);
    final locale = Localizations.localeOf(context).languageCode;
    final request = CancelToken();
    final store = _store;
    final conversationId = _conversationId;
    setState(() {
      if (retry && _failedQuestion != null && _messages.isNotEmpty) {
        _messages.removeLast();
      }
      _failedQuestion = null;
      _error = null;
      _partial = '';
      _request = request;
      _messages.add(question);
      _typing = true;
      _quota = false;
    });
    final history = assistantRequestMessages(
      _messages.take(_messages.length - 1).map(
        (message) => (role: message.role, text: message.text),
      ),
      text,
    );
    final api = widget.api ?? AssistantApi(ref.read(dioProvider));
    try {
      final events = <SseEvent>[];
      final partial = StringBuffer();
      var done = false;
      await for (final event in api.streamChat(
        history,
        locale: locale,
        cancelToken: request,
      )) {
        if (!mounted || request.isCancelled) return;
        events.add(event);
        if (event.name == 'token') {
          partial.write(parseReply(<SseEvent>[event]).text);
          setState(() => _partial = partial.toString());
        } else if (event.name == 'error') {
          throw _AssistantReplyError(
            parseReply(<SseEvent>[event]).error ?? 'AI_UNAVAILABLE',
          );
        } else if (event.name == 'done') {
          done = true;
          break;
        }
      }
      if (!done) throw const _AssistantReplyError('AI_UNAVAILABLE');
      final reply = parseReply(events);
      if (reply.text.trim().isEmpty && reply.cards.isEmpty) {
        throw const _AssistantReplyError('AI_UNAVAILABLE');
      }
      final cards = <ChatCardView>[
        for (final card in reply.cards) chatCardFromWire(card),
      ];
      final sources = <ChatSource>[
        for (final source in reply.sources)
          ChatSource(
            id: source['id'] as String? ?? '',
            title: source['title'] as String? ?? '',
            excerpt: source['excerpt'] as String? ?? '',
            url: source['source_url'] as String? ?? '',
          ),
      ];
      if (!mounted || request.isCancelled) return;
      final answer = ChatMessageView(
        role: 'assistant',
        text: reply.text,
        cards: cards,
        sources: sources,
      );
      setState(() {
        _partial = '';
        _request = null;
        _messages.add(answer);
      });
      try {
        final id = await store.addExchange(
          conversationId: conversationId,
          question: question,
          reply: answer,
        );
        if (!mounted) return;
        _conversationId = id;
        await _refreshHistory();
      } on Object {
        // A completed answer stays visible even if local storage fails.
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).assistantHistoryFailed),
            ),
          );
        }
      }
    } on _AssistantReplyError catch (error) {
      _fail(text, error.code);
    } on DioException catch (error) {
      final failure = mapDioException(await decodeStreamFailure(error));
      final code = switch (failure) {
        ApiProblem() => failure.code,
        NetworkUnavailable() => 'NETWORK',
        Timeout() => 'TIMEOUT',
        _ => 'AI_UNAVAILABLE',
      };
      if (!request.isCancelled) _fail(text, code);
    } on Object {
      if (!request.isCancelled) _fail(text, 'AI_UNAVAILABLE');
    } finally {
      if (mounted && !request.isCancelled) {
        setState(() {
          _typing = false;
          _request = null;
          _partial = '';
        });
      }
    }
  }

  void _fail(String question, String code) {
    if (!mounted) return;
    setState(() {
      _failedQuestion = question;
      _error = code;
      _quota = code == 'AI_QUOTA_EXCEEDED';
      if (code == 'AI_CONSENT_REQUIRED') _consent = false;
    });
  }

  void _stop() {
    final request = _request;
    if (request == null) return;
    request.cancel();
    setState(() {
      _request = null;
      _typing = false;
      _partial = '';
      _error = 'STOPPED';
      _failedQuestion = _messages.last.text;
    });
  }

  void _retry() {
    final text = _failedQuestion;
    if (text != null) unawaited(_send(text, retry: true));
  }

  void _newChat() {
    if (_typing) return;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _stopSpeech();
    }
    setState(() {
      _error = null;
      _failedQuestion = null;
      _messages.clear();
      _chatRevision++;
      _conversationId = null;
      _quota = false;
    });
  }

  Future<bool> _confirmSwap(ChatCardView card) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final item = card.planItemId;
    final meal = card.mealId;
    if (item == null || item == 0 || meal == null) return false;
    try {
      await ref
          .read(planRepositoryProvider)
          .swap(planItemId: item, mealId: meal);
      return true;
    } on PlanRequestException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error.code == 'SWAP_REJECTED'
                ? l10n.assistantSwapRejected
                : l10n.assistantSwapFailed,
          ),
        ),
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.assistantSwapFailed)));
    }
    return false;
  }

  Future<void> _speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      await _assistantSpeech.invokeMethod<void>(
        'speak',
        <String, String>{
          'text': text,
          'locale': Localizations.localeOf(context).languageCode,
        },
      );
    } on PlatformException {
      _speechUnavailable();
    } on MissingPluginException {
      _speechUnavailable();
    }
  }

  void _speechUnavailable() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).assistantSpeechUnavailable),
        ),
      );
    }
  }

  void _stopSpeech() {
    unawaited(
      _assistantSpeech.invokeMethod<void>('stop').catchError((Object _) {}),
    );
  }

  void _rate(bool up) {
    final id = 'c${_conversationId ?? 0}-m${_messages.length}';
    unawaited(
      ref
          .read(dioProvider)
          .post<void>(
            '/api/v1/assistant/feedback',
            data: <String, String>{
              'message_id': id,
              'rating': up ? 'up' : 'down',
            },
          )
          .then<void>((_) {}, onError: (Object _) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_history) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? _) {
          if (!didPop) setState(() => _history = false);
        },
        child: AssistantHistoryView(
          conversations: _conversations,
          onBack: () => setState(() => _history = false),
          onOpen: (int id) => unawaited(_open(id)),
          onDelete: (int id) async {
            await _store.delete(id);
            if (_conversationId == id) _newChat();
            await _refreshHistory();
          },
          onDeleteAll: () async {
            await _store.deleteAll();
            _newChat();
            await _refreshHistory();
          },
        ),
      );
    }
    return AssistantChatView(
      key: ValueKey<int>(_chatRevision),
      initialTopic: _initialTopic,
      messages: <ChatMessageView>[
        ..._messages,
        if (_partial.isNotEmpty)
          ChatMessageView(role: 'assistant', text: _partial),
      ],
      typing: _typing,
      errorCode: _error,
      onRetry: _failedQuestion == null || _quota ? null : _retry,
      onStop: _request == null ? null : _stop,
      onSpeak: !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? _speak
          : null,
      onStopSpeech:
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? _stopSpeech
          : null,
      showConsent: !_consent,
      quotaReached: _quota,
      onSend: (String text) => unawaited(_send(text)),
      onAcceptConsent: () => unawaited(_accept()),
      onLater: () => context.pop(),
      onHistory: _typing ? null : () => setState(() => _history = true),
      onNewChat: _newChat,
      onRate: _rate,
      voice: _voice,
      onConfirm: _confirmSwap,
    );
  }
}

/// Meals of a find_meals card or the options of a swap card.
List<ChatMealOption> chatMeals(Object? raw) {
  return <ChatMealOption>[
    if (raw is List)
      for (final item in raw)
        if (item is Map && item['meal_id'] is int)
          ChatMealOption(
            mealId: item['meal_id'] as int,
            name: item['meal_name'] as String? ?? '',
            kcal: (item['kcal'] as num?)?.round(),
          ),
  ];
}

class _AssistantReplyError implements Exception {
  const _AssistantReplyError(this.code);

  final String code;
}

/// Parses the full typed payload of every assistant card. Unknown fields
/// never mutate nutrition, logging, or health calculations.
ChatCardView chatCardFromWire(Map<String, Object?> wire) {
  final options = chatMeals(wire['meals'] ?? wire['options']);
  final counts = <String, int>{};
  final raw = wire['category_counts'];
  if (raw is Map) {
    for (final entry in raw.entries) {
      if (entry.key is String && entry.value is int) {
        counts[entry.key as String] = entry.value as int;
      }
    }
  }
  final mealId = wire['meal_id'];
  return ChatCardView(
    type: wire['type'] as String? ?? '',
    title: wire['title'] as String? ?? wire['meal_name'] as String? ?? '',
    planItemId: wire['plan_item_id'] as int?,
    mealId: mealId is int
        ? mealId
        : options.isNotEmpty
            ? options.first.mealId
            : null,
    meals: options,
    suggestions: <String>[
      for (final item in (wire['suggestions'] as List?) ?? const <Object>[])
        item.toString(),
    ],
    slot: wire['slot'] as String?,
    barcode: wire['barcode'] as String?,
    found: wire['found'] as bool?,
    grade: wire['grade']?.toString(),
    reasons: <String>[
      for (final item in (wire['reasons'] as List?) ?? const <Object>[])
        item.toString(),
    ],
    days: wire['days'] as int?,
    categoryCounts: counts,
    bpMeanRounded: wire['bp_mean_rounded'] as int?,
    glucoseMeanRounded: wire['glucose_mean_rounded'] as int?,
  );
}

/// Describe the consent endpoint failure without leaking the response body.
/// The AI chat model has not been called at this stage.
String assistantConsentFailureMessage(
  AppLocalizations l10n,
  AppFailure failure,
) {
  return switch (failure) {
    ApiProblem(code: 'AI_DISABLED') => l10n.assistantConsentServerDisabled,
    ApiProblem(code: 'AI_AGE_RESTRICTED') => l10n.assistantConsentAgeRestricted,
    ApiProblem(code: 'PROFILE_NOT_FOUND') => l10n.failureProfileNotFound,
    ApiProblem(code: 'UNAUTHORIZED') => l10n.assistantConsentSessionExpired,
    ApiProblem(code: 'TOKEN_INVALID') => l10n.assistantConsentSessionExpired,
    ApiProblem(code: 'TOKEN_REUSED') => l10n.assistantConsentSessionExpired,
    ApiProblem(code: 'RATE_LIMITED') => l10n.assistantTimeout,
    ApiProblem(:final code) => '${l10n.assistantError} ($code)',
    NetworkUnavailable() => l10n.assistantNetworkError,
    Timeout() => l10n.assistantTimeout,
    UnexpectedResponse(:final status) =>
      '${l10n.assistantError} (HTTP ${status ?? '-'})',
  };
}
