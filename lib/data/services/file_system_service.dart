import 'dart:io';

class FileSystemService {
  const FileSystemService();

  Future<String> read(String path) => File(path).readAsString();

  Future<void> write(String path, String content) =>
      File(path).writeAsString(content, flush: true);
}
