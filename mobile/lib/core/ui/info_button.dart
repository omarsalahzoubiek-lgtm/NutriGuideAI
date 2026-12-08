import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'motion.dart';

/// A short, optional explanation that does not crowd the main task.
class AppInfoButton extends StatelessWidget {
  const AppInfoButton({required this.title, required this.body, super.key});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: title,
    icon: Icon(Icons.info_outline_rounded, color: context.appColors.fg2),
    onPressed: () => showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(body, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(MaterialLocalizations.of(context).closeButtonLabel),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
