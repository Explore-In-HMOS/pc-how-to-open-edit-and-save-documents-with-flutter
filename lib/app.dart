import 'package:flutter/material.dart';

import 'ui/editor/editor_screen.dart';
import 'ui/editor/editor_view_model.dart';

class DocumentsApp extends StatelessWidget {
  const DocumentsApp({super.key, required this.viewModel});

  final EditorViewModel viewModel;

  static ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0A59F7),
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      visualDensity: VisualDensity.compact,
      // The default hover colour (4 %) is hard to see with a mouse; use the
      // Material 3 state layer (onSurface at 8 %).
      hoverColor: scheme.onSurface.withValues(alpha: 0.08),
      listTileTheme: ListTileThemeData(
        selectedTileColor: scheme.secondaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: EditorViewModel.appName,
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: EditorScreen(viewModel: viewModel),
    );
  }
}
