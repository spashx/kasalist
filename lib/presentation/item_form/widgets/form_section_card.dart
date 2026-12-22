// RQ-OBJ-005 / DEC-SCR-010
// Material 3 card wrapping one titled section of the item form.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';

/// Titled card grouping related form fields -- DEC-SCR-010.
/// RQ-OBJ-005
class FormSectionCard extends StatelessWidget {
  const FormSectionCard({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  // RQ-OBJ-005
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.formFieldSpacing),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.formPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppConstants.formFieldSpacing),
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: AppConstants.formFieldSpacing),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
