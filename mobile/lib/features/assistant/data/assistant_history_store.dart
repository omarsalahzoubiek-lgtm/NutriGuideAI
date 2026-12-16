import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../presentation/chat_view.dart';

/// One past conversation in the history list.
class ConversationSummary {
  const ConversationSummary({required this.id, required this.title});

  final int id;
  final String title;
}

/// The on-device chat history, built from the app database.
final assistantHistoryStoreProvider = Provider<AssistantHistoryStore>(
  (ref) => AssistantHistoryStore(ref.watch(appDatabaseProvider)),
);

/// Assistant conversations on the device. Nothing here goes to the server.
class AssistantHistoryStore {
  AssistantHistoryStore(this._db);

  final AppDatabase _db;

  /// Newest first.
  Future<List<ConversationSummary>> conversations() async {
    final rows =
        await (_db.select(_db.assistantConversations)
              ..orderBy(<OrderClauseGenerator<$AssistantConversationsTable>>[
                (t) => OrderingTerm.desc(t.updatedAt),
                (t) => OrderingTerm.desc(t.id),
              ]))
            .get();
    return <ConversationSummary>[
      for (final row in rows) ConversationSummary(id: row.id, title: row.title),
    ];
  }

  /// Appends one exchange. Starts a conversation when [conversationId] is null
  /// and returns the id used.
  Future<int> addExchange({
    required int? conversationId,
    required ChatMessageView question,
    required ChatMessageView reply,
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    return _db.transaction(() async {
      final id =
          conversationId ??
          await _db
              .into(_db.assistantConversations)
              .insert(
                AssistantConversationsCompanion.insert(
                  title: question.text,
                  updatedAt: at,
                ),
              );
      if (conversationId != null) {
        await (_db.update(_db.assistantConversations)
              ..where((t) => t.id.equals(id)))
            .write(AssistantConversationsCompanion(updatedAt: Value(at)));
      }
      for (final message in <ChatMessageView>[question, reply]) {
        await _db
            .into(_db.assistantMessages)
            .insert(
              AssistantMessagesCompanion.insert(
                conversationId: id,
                role: message.role,
                body: message.text,
                cardJson: Value(_encode(message)),
                createdAt: at,
              ),
            );
      }
      return id;
    });
  }

  Future<List<ChatMessageView>> messages(int conversationId) async {
    final rows =
        await (_db.select(_db.assistantMessages)
              ..where((t) => t.conversationId.equals(conversationId))
              ..orderBy(<OrderClauseGenerator<$AssistantMessagesTable>>[
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    return <ChatMessageView>[for (final row in rows) _decode(row)];
  }

  Future<void> delete(int conversationId) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.assistantMessages,
      )..where((t) => t.conversationId.equals(conversationId))).go();
      await (_db.delete(
        _db.assistantConversations,
      )..where((t) => t.id.equals(conversationId))).go();
    });
  }

  Future<void> deleteAll() async {
    await _db.transaction(() async {
      await _db.delete(_db.assistantMessages).go();
      await _db.delete(_db.assistantConversations).go();
    });
  }
}

String? _encode(ChatMessageView message) {
  if (message.cards.isEmpty && message.sources.isEmpty) return null;
  return jsonEncode(<String, Object?>{
    'cards': <Map<String, Object?>>[
      for (final card in message.cards)
        <String, Object?>{
          'type': card.type,
          'title': card.title,
          'suggestions': card.suggestions,
          'plan_item_id': card.planItemId,
          'meal_id': card.mealId,
          'slot': card.slot,
          'barcode': card.barcode,
          'found': card.found,
          'grade': card.grade,
          'reasons': card.reasons,
          'days': card.days,
          'category_counts': card.categoryCounts,
          'bp_mean_rounded': card.bpMeanRounded,
          'glucose_mean_rounded': card.glucoseMeanRounded,
          'meals': <Map<String, Object?>>[
            for (final meal in card.meals)
              <String, Object?>{
                'meal_id': meal.mealId,
                'meal_name': meal.name,
                'kcal': meal.kcal,
              },
          ],
        },
    ],
    'sources': <Map<String, Object?>>[
      for (final source in message.sources)
        <String, Object?>{
          'id': source.id,
          'title': source.title,
          'excerpt': source.excerpt,
          'url': source.url,
        },
    ],
  });
}

ChatMessageView _decode(AssistantMessage row) {
  final raw = row.cardJson;
  final data = raw == null
      ? const <String, Object?>{}
      : jsonDecode(raw) as Map<String, Object?>;
  return ChatMessageView(
    role: row.role,
    text: row.body,
    cards: <ChatCardView>[
      for (final card in (data['cards'] as List?) ?? const <Object?>[])
        if (card is Map)
          ChatCardView(
            type: card['type'] as String? ?? '',
            title: card['title'] as String? ?? '',
            suggestions: <String>[
              for (final item in (card['suggestions'] as List?) ?? const [])
                item.toString(),
            ],
            planItemId: card['plan_item_id'] as int?,
            mealId: card['meal_id'] as int?,
            slot: card['slot'] as String?,
            barcode: card['barcode'] as String?,
            found: card['found'] as bool?,
            grade: card['grade'] as String?,
            reasons: <String>[
              for (final reason
                  in (card['reasons'] as List?) ?? const <Object>[])
                reason.toString(),
            ],
            days: card['days'] as int?,
            categoryCounts: <String, int>{
              for (final entry
                  in ((card['category_counts'] as Map?) ??
                          const <String, int>{})
                      .entries)
                if (entry.key is String && entry.value is int)
                  entry.key as String: entry.value as int,
            },
            bpMeanRounded: card['bp_mean_rounded'] as int?,
            glucoseMeanRounded: card['glucose_mean_rounded'] as int?,
            meals: <ChatMealOption>[
              for (final meal in (card['meals'] as List?) ?? const <Object?>[])
                if (meal is Map && meal['meal_id'] is int)
                  ChatMealOption(
                    mealId: meal['meal_id'] as int,
                    name: meal['meal_name'] as String? ?? '',
                    kcal: meal['kcal'] as int?,
                  ),
            ],
          ),
    ],
    sources: <ChatSource>[
      for (final source in (data['sources'] as List?) ?? const <Object?>[])
        if (source is Map)
          ChatSource(
            id: source['id'] as String? ?? '',
            title: source['title'] as String? ?? '',
            excerpt: source['excerpt'] as String? ?? '',
            url: source['url'] as String? ?? '',
          ),
    ],
  );
}
