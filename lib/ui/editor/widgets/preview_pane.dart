import 'package:flutter/material.dart';

import '../../core/desktop_context_menu.dart';

/// The text, read-only and selectable. No Markdown rendering.
class PreviewPane extends StatefulWidget {
  const PreviewPane({super.key, required this.text, required this.isMouse});

  final String text;
  final ValueGetter<bool> isMouse;

  @override
  State<PreviewPane> createState() => _PreviewPaneState();
}

class _PreviewPaneState extends State<PreviewPane> {
  final _scroll = ScrollController();
  // The selection inside has no visible focus, so Tab skips it; the editor
  // holds the same text.
  final _focus = FocusNode(skipTraversal: true);

  @override
  void dispose() {
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      focusNode: _focus,
      contextMenuBuilder: (context, state) => buildTextContextMenu(
        context: context,
        isMouse: widget.isMouse(),
        anchors: state.contextMenuAnchors,
        items: state.contextMenuButtonItems,
      ),
      child: Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              widget.text,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ),
    );
  }
}
