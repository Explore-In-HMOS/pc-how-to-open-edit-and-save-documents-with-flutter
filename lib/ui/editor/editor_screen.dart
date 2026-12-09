import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/desktop_context_menu.dart';
import 'editor_view_model.dart';
import 'widgets/editor_toolbar.dart';
import 'widgets/preview_pane.dart';
import 'widgets/status_bar.dart';
import 'widgets/unsaved_changes_dialog.dart';

class NewDocumentIntent extends Intent {
  const NewDocumentIntent();
}

class OpenDocumentIntent extends Intent {
  const OpenDocumentIntent();
}

class SaveDocumentIntent extends Intent {
  const SaveDocumentIntent();
}

class SaveDocumentAsIntent extends Intent {
  const SaveDocumentAsIntent();
}

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.viewModel});

  final EditorViewModel viewModel;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const _shortcuts = <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.keyN, control: true):
        NewDocumentIntent(),
    SingleActivator(LogicalKeyboardKey.keyO, control: true):
        OpenDocumentIntent(),
    SingleActivator(LogicalKeyboardKey.keyS, control: true):
        SaveDocumentIntent(),
    SingleActivator(LogicalKeyboardKey.keyS, control: true, shift: true):
        SaveDocumentAsIntent(),
  };

  final _controller = TextEditingController();
  final _editorFocus = FocusNode();
  final _editorScroll = ScrollController();
  late final Map<Type, Action<Intent>> _actions = {
    NewDocumentIntent: CallbackAction<NewDocumentIntent>(
      onInvoke: (_) => _newDocument(),
    ),
    OpenDocumentIntent: CallbackAction<OpenDocumentIntent>(
      onInvoke: (_) => _open(),
    ),
    SaveDocumentIntent: CallbackAction<SaveDocumentIntent>(
      onInvoke: (_) => _save(),
    ),
    SaveDocumentAsIntent: CallbackAction<SaveDocumentAsIntent>(
      onInvoke: (_) => _saveAs(),
    ),
  };
  int _loadCount = -1;

  EditorViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_syncFromViewModel);
    _controller.addListener(_syncToViewModel);
    _syncFromViewModel();
  }

  @override
  void dispose() {
    _vm.removeListener(_syncFromViewModel);
    _controller.dispose();
    _editorFocus.dispose();
    _editorScroll.dispose();
    super.dispose();
  }

  void _syncFromViewModel() {
    final systemOpen = _vm.takeSystemOpenRequest();
    // Not from inside the notification: the dialog needs a finished frame.
    if (systemOpen != null) Future.microtask(() => _openPath(systemOpen));
    if (_vm.loadCount == _loadCount) return;
    _loadCount = _vm.loadCount;
    _controller.value = TextEditingValue(
      text: _vm.text,
      selection: const TextSelection.collapsed(offset: 0),
    );
  }

  void _syncToViewModel() {
    _vm.updateText(_controller.text);
    _vm.updateCursor(_controller.selection.extentOffset);
  }

  /// Returns true when the current text may be replaced.
  Future<bool> _confirmDiscard() async {
    if (!_vm.isDirty) return true;
    final choice = await showUnsavedChangesDialog(context, _vm.name);
    return switch (choice) {
      UnsavedChoice.save => _vm.save(),
      UnsavedChoice.discard => true,
      UnsavedChoice.cancel => false,
    };
  }

  Future<void> _newDocument() async {
    if (await _confirmDiscard()) _vm.newDocument();
    _focusEditor();
  }

  Future<void> _open() async {
    if (await _confirmDiscard()) await _vm.open();
    _focusEditor();
  }

  Future<void> _openPath(String path) async {
    if (!mounted) return;
    if (await _confirmDiscard()) await _vm.openPath(path);
    _focusEditor();
  }

  Future<void> _save() async {
    await _vm.save();
    _focusEditor();
  }

  Future<void> _saveAs() async {
    if (!_vm.canSaveAs) return;
    await _vm.saveAs();
    _focusEditor();
  }

  void _focusEditor() {
    if (mounted) _editorFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: _shortcuts,
      child: Actions(
        actions: _actions,
        child: Scaffold(
          body: ListenableBuilder(
            listenable: _vm,
            // On HarmonyOS PC the system title bar shows this title and
            // follows changes, so the dirty marker needs no plugin.
            builder: (context, _) => Title(
              title: _vm.title,
              color: Theme.of(context).colorScheme.primary,
              child: Column(
                children: [
                  EditorToolbar(
                    recent: _vm.recent,
                    canSaveAs: _vm.canSaveAs,
                    showPreview: _vm.showPreview,
                    onNew: _vm.busy ? null : _newDocument,
                    onOpen: _vm.busy ? null : _open,
                    onSave: _vm.busy ? null : _save,
                    onSaveAs: _vm.busy ? null : _saveAs,
                    onOpenRecent: _vm.busy ? null : _openPath,
                    onTogglePreview: _vm.togglePreview,
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: PointerKindTracker(
                      builder: (context, isMouse) => _EditorArea(
                        controller: _controller,
                        focusNode: _editorFocus,
                        scrollController: _editorScroll,
                        previewText: _vm.showPreview ? _vm.text : null,
                        isMouse: isMouse,
                      ),
                    ),
                  ),
                  StatusBar(
                    line: _vm.line,
                    column: _vm.column,
                    characterCount: _vm.characterCount,
                    isDirty: _vm.isDirty,
                    error: _vm.error,
                    onDismissError: _vm.clearError,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditorArea extends StatelessWidget {
  const _EditorArea({
    required this.controller,
    required this.focusNode,
    required this.scrollController,
    required this.previewText,
    required this.isMouse,
  });

  static const _maxPaneWidth = 960.0;

  final TextEditingController controller;
  final FocusNode focusNode;
  final ScrollController scrollController;
  final String? previewText;
  final ValueGetter<bool> isMouse;

  @override
  Widget build(BuildContext context) {
    final previewText = this.previewText;
    final editor = Scrollbar(
      controller: scrollController,
      thumbVisibility: true,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        scrollController: scrollController,
        autofocus: true,
        expands: true,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        textAlignVertical: TextAlignVertical.top,
        contextMenuBuilder: (context, state) => buildTextContextMenu(
          context: context,
          isMouse: isMouse(),
          anchors: state.contextMenuAnchors,
          items: state.contextMenuButtonItems,
        ),
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 14,
          height: 1.5,
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
          hintText: 'Start typing…',
        ),
      ),
    );
    if (previewText == null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxPaneWidth),
          child: editor,
        ),
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxPaneWidth * 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: editor),
            const VerticalDivider(width: 1),
            Expanded(
              child: PreviewPane(text: previewText, isMouse: isMouse),
            ),
          ],
        ),
      ),
    );
  }
}
