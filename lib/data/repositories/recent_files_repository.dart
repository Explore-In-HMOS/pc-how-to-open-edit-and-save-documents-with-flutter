import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

class RecentFilesRepository {
  RecentFilesRepository(this._prefs);

  static const maxEntries = 5;
  static const _key = 'recent_files';

  final SharedPreferences _prefs;

  /// Most recent first. Returns an empty list if the list cannot be read.
  List<String> load() {
    try {
      return _prefs.getStringList(_key) ?? const [];
    } catch (e, st) {
      log('load recent files failed', error: e, stackTrace: st);
      return const [];
    }
  }

  /// Moves [path] to the top and returns the new list.
  Future<List<String>> add(String path) async {
    final paths = [
      path,
      ...load().where((p) => p != path),
    ].take(maxEntries).toList();
    try {
      await _prefs.setStringList(_key, paths);
    } catch (e, st) {
      log('save recent files failed', error: e, stackTrace: st);
    }
    return paths;
  }
}
