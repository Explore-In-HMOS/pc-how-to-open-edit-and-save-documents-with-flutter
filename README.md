> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/pc-how-to-open-edit-and-save-documents-with-flutter/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# How To Open, Edit And Save Documents On HarmonyOS, Including Open With

This codelab builds a small desktop text editor for HarmonyOS PC (2in1) with Flutter for HarmonyOS, the Flutter fork that adds HarmonyOS as a platform. It opens `.md` and `.txt` files with the system file dialog, edits them in a monospace editor, saves them back, keeps a list of recent files, shows a read-only preview, and opens files that the user sends to it with "Open with" in the Files app.

The Dart side is plain Flutter. What this codelab shows is the HarmonyOS side around it: which `file_picker` value points at the user's file (the plugin returns a copy in the app cache as `path`), how to work around the adapted `saveFile`, how the system title bar shows the unsaved marker without a window plugin, how text fields get a desktop right-click menu on a 2in1, what happens with paste and the Chinese input method, and how a skill in `module.json5` and a few lines of ArkTS in `EntryAbility.ets` bring a file from the Files app into Dart.

# Preview

<div>
  <img src="./screenshots/1.png" width="24%"/>
  <img src="./screenshots/2.png" width="24%"/>
  <img src="./screenshots/3.png" width="24%"/>
  <img src="./screenshots/4.png" width="24%"/>
</div>

# Use Cases

- Start a new document with the New button or `Ctrl+N`.

- Open a `.md` or `.txt` file with the Open button or `Ctrl+O`: the system Open dialog appears, with one file type entry per extension.

- Edit the text; the system title bar shows a `•` before the file name and the status bar shows Unsaved, the line, the column and the character count.

- Save with the Save button or `Ctrl+S`: the text is written to the file the user opened.

- Save as with the Save as button or `Ctrl+Shift+S` after a file was opened in the session: the system Save as dialog suggests the current name.

- Reopen one of the last five files from the Recent menu. After the app was closed, a file may have to be opened again with Open (see Constraints and Restrictions).

- Show or hide the read-only preview with the Preview toggle; select text in it with the mouse.

- Right-click selected text with a mouse for Cut (`Ctrl+X`), Copy (`Ctrl+C`), Paste (`Ctrl+V`) and Select all (`Ctrl+A`); Esc closes the menu.

- Type Chinese with the system pinyin input method; the candidates appear below the caret.

- In the Files app, right-click a `.md` or `.txt` file, choose Open with and pick the app, whether it is closed or running.

- When New, Open, Recent or Open with would replace unsaved text, choose Save, Don't save or Cancel; Enter saves, Esc cancels.

# Technology

## Stack

- Language: Dart 3.11.5, ArkTS
- Framework: Flutter for HarmonyOS 3.41.9+ohos-1.0.2, HarmonyOS SDK 6.1.1 (API 24)
- Packages: adapted `file_picker_ohos` 10.3.8 (`10.3.8-ohos-1.0.0`) and `shared_preferences` 2.5.4 (`shared_preferences-v2.5.4-ohos-1.0.1`) (git dependencies, see `pubspec.yaml`)
- Tools: DevEco Studio 6.1.1, VS Code

# Directory Structure

```
lib/
├── main.dart                                Wiring: services, repositories, view model; starts Open with
├── app.dart                                 MaterialApp, light and dark theme
├── data/
│   ├── services/
│   │   ├── file_picker_service.dart         file_picker: Open dialog, Save as dialog
│   │   ├── file_system_service.dart         dart:io read and write
│   │   └── open_with_service.dart           MethodChannel for files from the Files app
│   └── repositories/
│       ├── document_repository.dart         URI to path, open, save, Save as workaround, readable errors
│       └── recent_files_repository.dart     Last five paths in shared_preferences
├── domain/models/document.dart              Path, name, content
└── ui/
    ├── core/desktop_context_menu.dart       Desktop right-click menu for mouse, touch toolbar for touch
    └── editor/
        ├── editor_view_model.dart           Text, dirty state, recent files, errors; new, open, save, save as
        ├── editor_screen.dart               Shortcuts, window title, editor and preview layout
        └── widgets/
            ├── editor_toolbar.dart          Toolbar buttons with shortcut tooltips, Recent menu
            ├── status_bar.dart              Line, column, characters, Saved/Unsaved, errors
            ├── preview_pane.dart            Read-only text in SelectionArea
            └── unsaved_changes_dialog.dart  Save / Don't save / Cancel
pubspec.yaml                                 Adapted packages
ohos/entry/src/main/
├── module.json5                             "2in1" device type, opens at 1100 × 720, Open with skill for .md and .txt
├── ets/entryability/EntryAbility.ets        Passes the file URI from onCreate and onNewWant to Dart
└── resources/base/element/string.json       App name shown in the Open with list
```

# Constraints and Restrictions

- `file_picker` from pub.dev does not work on HarmonyOS; use the adapted `file_picker_ohos`. Its TAG table has no row for Flutter 3.41, so the 3.35 row is used.
- `PlatformFile.path` is a copy in the app cache; use the path in `PlatformFile.identifier` to read and write the user's file.
- The adapted `saveFile` does not write the given bytes and fails before a file was opened, so Save as works only after a file was opened in the session.
- File access from the Open dialog or Open with ends when the app closes; a recent file may have to be opened again.
- The window close button cannot be intercepted; closing the window discards unsaved changes.
- Paste does not work: `ohos.permission.READ_PASTEBOARD` is a restricted permission and a Flutter app cannot use `PasteButton`.

## Supported Devices

- HarmonyOS PC (2in1) devices

# License

**How To Open, Edit And Save Documents On HarmonyOS, Including Open With** is distributed under the terms of the MIT License.
See the [LICENSE](./LICENSE) for more information.
