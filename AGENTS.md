# How To Open, Edit And Save Documents On HarmonyOS, Including Open With

HarmonyOS PC codelab built with Flutter for HarmonyOS: a desktop editor for `.md` and `.txt` files with system Open and Save as dialogs, unsaved-changes handling, five recent files, a read-only preview, a desktop right-click menu, and "Open with" from the Files app. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | HarmonyOS PC, `deviceTypes: ["2in1"]` |
| Language | Dart (`sdk: ^3.11.5`) with Flutter; ArkTS for the HarmonyOS host |
| SDK | Flutter for HarmonyOS 3.41.9+ohos-1.0.2 and HarmonyOS SDK 6.1.1 (API 24), as stated in the README |
| Packages | `file_picker_ohos` (10.3.8-ohos-1.0.0) and `shared_preferences` (v2.5.4-ohos-1.0.1), git dependencies on gitcode.com |
| Permissions | None |
| Supported devices | HarmonyOS PC (2in1) devices |

## Layout

| Path | Role |
|---|---|
| `lib/main.dart`, `lib/app.dart` | Wiring of services, repositories and view model; `MaterialApp` and themes |
| `lib/data/services/` | File dialogs, `dart:io` read/write, Open with channel |
| `lib/data/repositories/document_repository.dart` | URI to path, open, save, Save as workaround, user-facing errors |
| `lib/data/repositories/recent_files_repository.dart` | Last five paths in `shared_preferences` |
| `lib/ui/editor/` | `EditorViewModel`, screen with shortcuts, toolbar, status bar, preview, unsaved-changes dialog |
| `lib/ui/core/desktop_context_menu.dart` | Desktop right-click menu |
| `ohos/entry/src/main/ets/entryability/EntryAbility.ets` | `FlutterAbility` that passes the opened file URI to Dart |
| `ohos/entry/src/main/module.json5` | Window size and the `viewData` skill for Markdown and plain text |

## Before it runs

- Install the Flutter for HarmonyOS SDK; the standard Flutter SDK has no `ohos` platform.
- `ohos/build-profile.json5` (SDK versions, signing, modules) is not in the repository. Restore it from a project generated with the same Flutter for HarmonyOS SDK before building.
- `ets/plugins/GeneratedPluginRegistrant`, imported by `EntryAbility.ets`, is also absent from the repository; the Flutter tool generates it.
- `flutter pub get` needs access to gitcode.com.

## How files reach Dart

- Use `PlatformFile.identifier` (the original file's URI); `path` is a copy in the app cache. `_pathOf` turns `file://docs/...` into a path for `dart:io`.
- The adapted `saveFile` ignores the bytes from Dart and works only after a file was picked in the session. `canSaveAs` guards this, and the repository writes the content itself afterwards.
- Open with uses the channel `documents/open_with`: on a cold start Dart calls `takeInitialUri`; while the app runs, `onNewWant` invokes `open`. Keep both paths and the channel name in sync on both sides.
- Access to a picked file ends when the app closes, so a recent file may fail to open.
- Paste does not work in the editor: `READ_PASTEBOARD` is restricted and Flutter cannot use `PasteButton`.

## Build and run

1. Run `flutter pub get` in the repository root.
2. Open `ohos/` in DevEco Studio 6.1.1 and set up signing under File > Project Structure > Signing Configs.
3. Run `flutter run` with a HarmonyOS PC connected, or `flutter build hap`.
4. Test Open with from the Files app twice: with the app closed and with it running.

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Keep the layers: widgets use the view model, the view model uses repositories, only services touch plugins and channels.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
