import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/core/db/app_database.dart';
import 'package:nutriguide/features/assistant/data/assistant_history_store.dart';
import 'package:nutriguide/features/assistant/presentation/chat_view.dart';

void main() {
  late AppDatabase db;
  late AssistantHistoryStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = AssistantHistoryStore(db);
  });

  tearDown(() => db.close());

  const question = ChatMessageView(role: 'user', text: 'شن نتعشى؟');
  const reply = ChatMessageView(
    role: 'assistant',
    text: 'هذه خيارات خفيفة',
    cards: <ChatCardView>[
      ChatCardView(type: 'swap_proposal', planItemId: 7, mealId: 3),
      ChatCardView(
        type: 'readings',
        days: 7,
        categoryCounts: <String, int>{'BP_STAGE_1': 2},
        bpMeanRounded: 120,
      ),
      ChatCardView(type: 'product', barcode: '1234', grade: 'B'),
      ChatCardView(type: 'log_proposal', mealId: 5, slot: 'DINNER'),
    ],
    sources: <ChatSource>[
      ChatSource(id: 'who-sodium-2012', title: 'WHO', excerpt: '2 g'),
    ],
  );

  test('an exchange starts a conversation titled by the question', () async {
    final id = await store.addExchange(
      conversationId: null,
      question: question,
      reply: reply,
    );
    final list = await store.conversations();
    expect(list.single.id, id);
    expect(list.single.title, 'شن نتعشى؟');
    final messages = await store.messages(id);
    expect(messages.map((m) => m.role), <String>['user', 'assistant']);
    expect(messages.last.cards.first.planItemId, 7);
    expect(messages.last.cards.first.mealId, 3);
    expect(messages.last.cards[1].categoryCounts['BP_STAGE_1'], 2);
    expect(messages.last.cards[1].bpMeanRounded, 120);
    expect(messages.last.cards[2].barcode, '1234');
    expect(messages.last.cards[3].slot, 'DINNER');
    expect(messages.last.sources.single.id, 'who-sodium-2012');
    expect(messages.first.cards, isEmpty);
  });

  test('a follow-up stays in the same conversation, newest first', () async {
    final first = await store.addExchange(
      conversationId: null,
      question: question,
      reply: reply,
      now: DateTime(2026, 11, 30, 9),
    );
    final second = await store.addExchange(
      conversationId: null,
      question: const ChatMessageView(role: 'user', text: 'الصوديوم'),
      reply: reply,
      now: DateTime(2026, 11, 30, 10),
    );
    await store.addExchange(
      conversationId: first,
      question: question,
      reply: reply,
      now: DateTime(2026, 11, 30, 11),
    );
    final list = await store.conversations();
    expect(list.map((c) => c.id), <int>[first, second]);
    expect(await store.messages(first), hasLength(4));
  });

  test('delete one and delete all', () async {
    final a = await store.addExchange(
      conversationId: null,
      question: question,
      reply: reply,
    );
    final b = await store.addExchange(
      conversationId: null,
      question: question,
      reply: reply,
    );
    await store.delete(a);
    expect((await store.conversations()).single.id, b);
    expect(await store.messages(a), isEmpty);
    await store.deleteAll();
    expect(await store.conversations(), isEmpty);
    expect(await db.select(db.assistantMessages).get(), isEmpty);
  });
}
