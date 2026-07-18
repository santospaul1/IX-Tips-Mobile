import 'package:flutter/material.dart';

/// Consistent section header used across all screens.
///
/// ```dart
/// SectionHeader(title: 'Predictions', action: TextButton(...))
/// ```
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? action;
  final double spacing;

  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.spacing = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: spacing),
      child: Row(
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          if (action != null) action!,
        ],
      ),
    );
  }
}
