import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/document_repository.dart';
import 'data/repositories/recent_files_repository.dart';
import 'data/services/file_picker_service.dart';
import 'data/services/file_system_service.dart';
import 'data/services/open_with_service.dart';
import 'ui/editor/editor_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final viewModel = EditorViewModel(
    documents: DocumentRepository(
      picker: FilePickerService(),
      fileSystem: const FileSystemService(),
      openWith: OpenWithService(),
    ),
    recentFiles: RecentFilesRepository(prefs),
  );
  runApp(DocumentsApp(viewModel: viewModel));
  await viewModel.start();
}
