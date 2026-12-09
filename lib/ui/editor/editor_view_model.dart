import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/document_repository.dart';
import '../../data/repositories/recent_files_repository.dart';
import '../../domain/models/document.dart';

class EditorViewModel extends ChangeNotifier {
  EditorViewModel({
    required DocumentRepository documents,
    required RecentFilesRepository recentFiles,
  }) : _documents = documents,
       _recentFiles = recentFiles,
       _recent = recentFiles.load();

  static const appName = 'Documents';

  final DocumentRepository _documents;
  final RecentFilesRepository _recentFiles;

  Document _document = const Document.untitled();
  String _savedContent = '';
  List<String> _recent;
  String? _error;
  bool _busy = false;
  bool _showPreview = false;
  int _line = 1;
  int _column = 1;
  int _loadCount = 0;
  String? _systemOpenRequest;
  StreamSubscription<String>? _systemOpens;

  String get text => _document.content;
  String get name => _document.name;
  bool get isDirty => _document.content != _savedContent;
  bool get canSaveAs => _documents.canSaveAs;
  List<String> get recent => List.unmodifiable(_recent);
  String? get error => _error;
  bool get busy => _busy;
  bool get showPreview => _showPreview;
  int get line => _line;
  int get column => _column;
  int get characterCount => _document.content.length;

  /// Changes each time a document is loaded, so the view knows when to
  /// replace the text in its controller.
  int get loadCount => _loadCount;

  String get title => '${isDirty ? '• ' : ''}$name — $appName';

  /// Starts listening for files opened from the Files app.
  Future<void> start() async {
    _systemOpens = _documents.systemOpens.listen(_requestOpen);
    final path = await _documents.takeInitialSystemOpen();
    if (path != null) _requestOpen(path);
  }

  /// A file the user opened with this app from the Files app, returned once.
  /// The view asks about unsaved changes, then calls [openPath].
  String? takeSystemOpenRequest() {
    final path = _systemOpenRequest;
    _systemOpenRequest = null;
    return path;
  }

  void _requestOpen(String path) {
    _systemOpenRequest = path;
    notifyListeners();
  }

  @override
  void dispose() {
    _systemOpens?.cancel();
    super.dispose();
  }

  void updateText(String text) {
    if (text == _document.content) return;
    _document = _document.copyWith(content: text);
    notifyListeners();
  }

  void updateCursor(int offset) {
    final before = _document.content.substring(
      0,
      offset.clamp(0, _document.content.length),
    );
    final lastBreak = before.lastIndexOf('\n');
    final line = '\n'.allMatches(before).length + 1;
    final column = before.length - lastBreak;
    if (line == _line && column == _column) return;
    _line = line;
    _column = column;
    notifyListeners();
  }

  void togglePreview() {
    _showPreview = !_showPreview;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void newDocument() => _load(const Document.untitled());

  Future<void> open() => _run(() async {
    final document = await _documents.open();
    if (document != null) await _opened(document);
  });

  Future<void> openPath(String path) => _run(() async {
    await _opened(await _documents.openPath(path));
  });

  /// Returns true when the document was written.
  Future<bool> save() => _runSave(() => _documents.save(_document));

  /// Returns true when the document was written.
  Future<bool> saveAs() => _runSave(() => _documents.saveAs(_document));

  Future<void> _opened(Document document) async {
    _load(document);
    _recent = await _recentFiles.add(document.path!);
    notifyListeners();
  }

  void _load(Document document) {
    _document = document;
    _savedContent = document.content;
    _line = 1;
    _column = 1;
    _loadCount++;
    notifyListeners();
  }

  Future<bool> _runSave(Future<Document?> Function() write) async {
    var saved = false;
    await _run(() async {
      final document = await write();
      if (document == null) return;
      // Keep any text typed while the save dialog was open.
      _document = document.copyWith(content: _document.content);
      _savedContent = document.content;
      _recent = await _recentFiles.add(document.path!);
      saved = true;
    });
    return saved;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } on DocumentException catch (e) {
      _error = e.message;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
