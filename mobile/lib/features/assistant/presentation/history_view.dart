import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/emoji.dart';
import '../data/assistant_history_store.dart';

/// Past conversations stored on the device.
class AssistantHistoryView extends StatelessWidget {
  const AssistantHistoryView({
    required this.conversations,
    required this.onOpen,
    required this.onDelete,
    required this.onDeleteAll,
    this.onBack,
    super.key,
  });

  final List<ConversationSummary> conversations;
  final ValueChanged<int> onOpen;
  final ValueChanged<int> onDelete;
  final VoidCallback onDeleteAll;

  /// Back to the chat; null leaves the default back button.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return AppScaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        foregroundColor: colors.fg,
        surfaceTintColor: Colors.transparent,
        leading: onBack == null ? null : BackButton(onPressed: onBack),
        title: Text(l10n.assistantHistory),
        actions: <Widget>[
          TextButton(
            key: const Key('assistant-delete-all'),
            onPressed: conversations.isEmpty ? null : onDeleteAll,
            child: Text(l10n.assistantDeleteAll),
          ),
        ],
      ),
      body: ListView(
        key: const Key('assistant-history-screen'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: <Widget>[
          Text(
            l10n.assistantHistoryNote,
            style: TextStyle(fontSize: 13, color: colors.fg3),
          ),
          const SizedBox(height: 12),
          if (conversations.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Column(
                children: <Widget>[
                  const Emoji('scroll', size: 56),
                  const SizedBox(height: 12),
                  Text(
                    l10n.assistantHistoryEmpty,
                    key: const Key('assistant-history-empty'),
                    style: TextStyle(color: colors.fg2),
                  ),
                ],
              ),
            ),
          for (var i = 0; i < conversations.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colors.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: Key('history-$i'),
                  leading: Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: colors.brand,
                  ),
                  title: Text(
                    conversations[i].title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onOpen(conversations[i].id),
                  trailing: IconButton(
                    key: Key('history-delete-$i'),
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    onPressed: () => onDelete(conversations[i].id),
                    icon: Icon(Icons.delete_outline_rounded, color: colors.fg3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
