import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/kit.dart';

/// Presents the existing Today state; it does not calculate nutrition targets
/// or request an AI response until the user explicitly opens the assistant.
class AssistantTodayCard extends StatelessWidget {
  const AssistantTodayCard({
    required this.onOpen,
    required this.onVoice,
    this.mealName,
    this.upcoming = false,
    this.hasSummary = false,
    super.key,
  });

  final String? mealName;
  final bool upcoming;
  final bool hasSummary;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onVoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final meal = mealName?.trim();
    final hasMeal = meal != null && meal.isNotEmpty;
    final topic = hasMeal
        ? (upcoming ? 'next' : 'current')
        : (hasSummary ? 'summary' : 'general');
    final hint = hasMeal
        ? (upcoming ? l10n.assistantTodayNext : l10n.assistantTodayCurrent)
        : (hasSummary
              ? l10n.assistantTodaySummary
              : l10n.assistantTodayGeneral);
    return AppCard(
      key: const Key('today-assistant-card'),
      tint: colors.brand,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.brandSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.auto_awesome_rounded, color: colors.brand),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.assistantTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      l10n.assistantTodaySubtitle,
                      style: TextStyle(fontSize: 12, color: colors.fg2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (hasMeal)
            Text(
              meal,
              key: const Key('today-assistant-meal'),
              style: TextStyle(color: colors.fg, fontWeight: FontWeight.w600),
            ),
          Text(
            hint,
            key: const Key('today-assistant-hint'),
            style: TextStyle(color: colors.fg2, height: 1.4),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  key: const Key('today-assistant'),
                  onPressed: () => onOpen(topic),
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                  label: Text(l10n.assistantAsk),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: colors.brand,
                    foregroundColor: colors.onBrand,
                  ),
                ),
              ),
              if (!kIsWeb) ...[
                const SizedBox(width: 8),
                IconButton.outlined(
                  key: const Key('today-assistant-voice'),
                  tooltip: l10n.assistantMic,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: colors.brand,
                  ),
                  onPressed: () => onVoice(topic),
                  icon: const Icon(Icons.mic_rounded),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
