import 'dart:typed_data';

import 'package:file_picker_ohos/file_picker_ohos.dart';

/// A file chosen in the system picker. [uri] is the `file://docs/...` URI of
/// the original file.
class PickedFile {
  const PickedFile({required this.uri, required this.name});

  final String uri;
  final String name;
}

class FilePickerService {
  static const extensions = ['md', 'txt'];

  bool _hasPicked = false;

  /// On HarmonyOS the plugin's save dialog only works after a file was picked
  /// in the same app session: it writes the bytes it kept from that pick and
  /// ignores the bytes passed from Dart.
  bool get canSaveAs => _hasPicked;

  Future<PickedFile?> pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    final file = result?.files.single;
    // `file.path` is a copy in the app cache; `identifier` is the original.
    final uri = file?.identifier;
    if (file == null || uri == null) return null;
    _hasPicked = true;
    return PickedFile(uri: uri, name: file.name);
  }

  /// Shows the system save dialog and returns the URI the user chose.
  ///
  /// [baseName] has no extension: the plugin appends the extension of the
  /// last picked file.
  Future<String?> pickSaveLocation(String baseName, Uint8List bytes) =>
      FilePicker.platform.saveFile(
        fileName: baseName,
        type: FileType.custom,
        allowedExtensions: extensions,
        bytes: bytes,
      );
}
