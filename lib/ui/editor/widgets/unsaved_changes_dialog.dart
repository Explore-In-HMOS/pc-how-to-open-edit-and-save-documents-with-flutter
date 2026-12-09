import 'package:flutter/material.dart';

enum UnsavedChoice { save, discard, cancel }

/// Esc and a click outside the dialog count as Cancel.
Future<UnsavedChoice> showUnsavedChangesDialog(
  BuildContext context,
  String name,
) async {
  final choice = await showDialog<UnsavedChoice>(
    context: context,
    builder: (context) => _UnsavedChangesDialog(name: name),
  );
  return choice ?? UnsavedChoice.cancel;
}

class _UnsavedChangesDialog extends StatelessWidget {
  const _UnsavedChangesDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      constraints: const BoxConstraints(maxWidth: 560),
      title: Text('Save changes to "$name"?'),
      content: const Text("Your changes will be lost if you don't save them."),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, UnsavedChoice.cancel),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, UnsavedChoice.discard),
          child: const Text("Don't save"),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.pop(context, UnsavedChoice.save),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
