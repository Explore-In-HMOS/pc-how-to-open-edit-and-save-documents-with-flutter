import 'package:flutter/material.dart';

class EditorToolbar extends StatelessWidget {
  const EditorToolbar({
    super.key,
    required this.recent,
    required this.canSaveAs,
    required this.showPreview,
    required this.onNew,
    required this.onOpen,
    required this.onSave,
    required this.onSaveAs,
    required this.onOpenRecent,
    required this.onTogglePreview,
  });

  final List<String> recent;
  final bool canSaveAs;
  final bool showPreview;
  final VoidCallback? onNew;
  final VoidCallback? onOpen;
  final VoidCallback? onSave;
  final VoidCallback? onSaveAs;
  final ValueChanged<String>? onOpenRecent;
  final VoidCallback onTogglePreview;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'New (Ctrl+N)',
            icon: const Icon(Icons.note_add_outlined),
            onPressed: onNew,
          ),
          IconButton(
            tooltip: 'Open… (Ctrl+O)',
            icon: const Icon(Icons.folder_open_outlined),
            onPressed: onOpen,
          ),
          IconButton(
            tooltip: 'Save (Ctrl+S)',
            icon: const Icon(Icons.save_outlined),
            onPressed: onSave,
          ),
          IconButton(
            tooltip: canSaveAs
                ? 'Save as… (Ctrl+Shift+S)'
                : 'Save as… (Ctrl+Shift+S): open a file first',
            icon: const Icon(Icons.save_as_outlined),
            onPressed: canSaveAs ? onSaveAs : null,
          ),
          _RecentMenu(recent: recent, onOpen: onOpenRecent),
          const Spacer(),
          IconButton(
            tooltip: showPreview ? 'Hide preview' : 'Show preview',
            isSelected: showPreview,
            icon: const Icon(Icons.vertical_split_outlined),
            selectedIcon: const Icon(Icons.vertical_split),
            onPressed: onTogglePreview,
          ),
        ],
      ),
    );
  }
}

class _RecentMenu extends StatelessWidget {
  const _RecentMenu({required this.recent, required this.onOpen});

  final List<String> recent;
  final ValueChanged<String>? onOpen;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: recent.isEmpty
          ? const [MenuItemButton(child: Text('No recent files'))]
          : [
              for (final path in recent)
                _RecentItem(path: path, onOpen: onOpen),
            ],
      builder: (context, controller, _) => IconButton(
        tooltip: 'Recent files',
        icon: const Icon(Icons.history),
        onPressed: onOpen == null
            ? null
            : () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

class _RecentItem extends StatelessWidget {
  const _RecentItem({required this.path, required this.onOpen});

  final String path;
  final ValueChanged<String>? onOpen;

  @override
  Widget build(BuildContext context) {
    final slash = path.lastIndexOf('/');
    final theme = Theme.of(context);
    return MenuItemButton(
      leadingIcon: const Icon(Icons.description_outlined),
      onPressed: onOpen == null ? null : () => onOpen!(path),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(path.substring(slash + 1), overflow: TextOverflow.ellipsis),
            Text(
              path.substring(0, slash.clamp(0, path.length)),
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
