import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/emoji.dart';

/// The one consent screen for photos, voice and chat. Hosts give it a
/// Scaffold; it brings its own Material so text never falls back.
class AiConsentScreen extends StatelessWidget {
  const AiConsentScreen({
    required this.onAccept,
    required this.onLater,
    this.onLocal,
    super.key,
  });

  final VoidCallback onAccept;
  final VoidCallback onLater;
  final VoidCallback? onLocal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final points = <(String, String)>[
      ('sparkles', l10n.aiConsentGemini),
      ('face-with-monocle', l10n.aiConsentReviewers),
      ('shield', l10n.aiConsentNever),
      ('stethoscope', l10n.aiConsentNotMedical),
      ('man', l10n.aiConsentAdults),
    ];
    return Material(
      color: colors.bg,
      child: Column(
        key: const Key('ai-consent'),
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12),
              children: <Widget>[
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: colors.heroGradient,
                    ),
                    alignment: Alignment.center,
                    child: const Emoji('shield', size: 44),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.aiConsentTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                for (final (emoji, point) in points)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.line),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Emoji(emoji, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            point,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: colors.fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FilledButton(
                  key: const Key('ai-consent-accept'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: onAccept,
                  child: Text(l10n.visionConsentAccept),
                ),
                if (onLocal != null)
                  TextButton(
                    key: const Key('assistant-use-local'),
                    onPressed: onLocal,
                    child: Text(l10n.assistantLocalAction),
                  ),
                const SizedBox(height: 4),
                TextButton(
                  key: const Key('ai-consent-later'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: onLater,
                  child: Text(l10n.aiConsentLater),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
