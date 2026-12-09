import 'package:flutter/material.dart';

class StatusBar extends StatelessWidget {
  const StatusBar({
    super.key,
    required this.line,
    required this.column,
    required this.characterCount,
    required this.isDirty,
    required this.error,
    required this.onDismissError,
  });

  final int line;
  final int column;
  final int characterCount;
  final bool isDirty;
  final String? error;
  final VoidCallback onDismissError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall;
    final error = this.error;
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: error == null
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 16,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          error,
                          overflow: TextOverflow.ellipsis,
                          style: style?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Dismiss',
                        iconSize: 16,
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close),
                        onPressed: onDismissError,
                      ),
                    ],
                  ),
          ),
          const SizedBox(width: 12),
          Text('Ln $line, Col $column', style: style),
          const SizedBox(width: 24),
          Text('$characterCount characters', style: style),
          const SizedBox(width: 24),
          Text(isDirty ? 'Unsaved' : 'Saved', style: style),
        ],
      ),
    );
  }
}
