import 'dart:convert';
import 'dart:developer';

import '../../domain/models/document.dart';
import '../services/file_picker_service.dart';
import '../services/file_system_service.dart';
import '../services/open_with_service.dart';

/// A failure with a message that can be shown to the user.
class DocumentException implements Exception {
  const DocumentException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DocumentRepository {
  DocumentRepository({
    required FilePickerService picker,
    required FileSystemService fileSystem,
    required OpenWithService openWith,
  }) : _picker = picker,
       _fileSystem = fileSystem,
       _openWith = openWith;

  final FilePickerService _picker;
  final FileSystemService _fileSystem;
  final OpenWithService _openWith;

  /// Paths of files opened with this app from the Files app while it runs.
  Stream<String> get systemOpens => _openWith.uris.map(_pathOf);

  /// The path of the file the app was started with, if any.
  Future<String?> takeInitialSystemOpen() async {
    try {
      final uri = await _openWith.takeInitialUri();
      return uri == null ? null : _pathOf(uri);
    } catch (e, st) {
      log('takeInitialUri failed', error: e, stackTrace: st);
      return null;
    }
  }

  bool get canSaveAs => _picker.canSaveAs;

  /// Returns null when the user cancels the dialog.
  Future<Document?> open() async {
    final PickedFile? picked;
    try {
      picked = await _picker.pickDocument();
    } catch (e, st) {
      log('pickDocument failed', error: e, stackTrace: st);
      throw const DocumentException('The file dialog could not be opened.');
    }
    if (picked == null) return null;
    return openPath(_pathOf(picked.uri));
  }

  Future<Document> openPath(String path) async {
    try {
      final content = await _fileSystem.read(path);
      return Document(path: path, name: _nameOf(path), content: content);
    } catch (e, st) {
      log('read $path failed', error: e, stackTrace: st);
      throw DocumentException('"${_nameOf(path)}" could not be opened.');
    }
  }

  /// Writes to the document's path, or asks for one if it has none.
  /// Returns null when the user cancels the dialog.
  Future<Document?> save(Document document) async {
    final path = document.path;
    if (path == null) return saveAs(document);
    await _write(path, document);
    return document;
  }

  /// Returns null when the user cancels the dialog.
  Future<Document?> saveAs(Document document) async {
    if (!canSaveAs) {
      throw const DocumentException(
        'Save as is available after you open a file in this session.',
      );
    }
    final bytes = utf8.encode(document.content);
    final String? uri;
    try {
      uri = await _picker.pickSaveLocation(_baseNameOf(document.name), bytes);
    } catch (e, st) {
      log('pickSaveLocation failed', error: e, stackTrace: st);
      throw const DocumentException('The save dialog could not be opened.');
    }
    if (uri == null) return null;
    final path = _pathOf(uri);
    final saved = document.copyWith(path: path, name: _nameOf(path));
    // The plugin wrote the bytes of the last opened file, not ours.
    await _write(path, saved);
    return saved;
  }

  Future<void> _write(String path, Document document) async {
    try {
      await _fileSystem.write(path, document.content);
    } catch (e, st) {
      log('write $path failed', error: e, stackTrace: st);
      throw DocumentException('"${document.name}" could not be saved.');
    }
  }

  /// `file://docs/storage/Users/...` -> `/storage/Users/...`, which dart:io
  /// can read and write after the user picked the file.
  static String _pathOf(String uri) {
    if (!uri.startsWith('file://')) return uri;
    final path = uri.substring(uri.indexOf('/', 'file://'.length));
    try {
      return Uri.decodeFull(path);
    } on ArgumentError {
      return path;
    }
  }

  static String _nameOf(String path) => path.split('/').last;

  static String _baseNameOf(String name) {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }
}
