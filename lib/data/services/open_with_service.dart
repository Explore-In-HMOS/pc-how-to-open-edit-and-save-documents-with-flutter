import 'dart:async';

import 'package:flutter/services.dart';

/// Files the user opens with this app from the Files app ("Open with").
/// `EntryAbility.ets` sends their URIs on this channel.
class OpenWithService {
  OpenWithService() {
    _channel.setMethodCallHandler(_handle);
  }

  static const _channel = MethodChannel('documents/open_with');

  final _uris = StreamController<String>.broadcast();

  /// URIs that arrive while the app is running.
  Stream<String> get uris => _uris.stream;

  /// The URI the app was started with, if any. Returns it only once.
  Future<String?> takeInitialUri() =>
      _channel.invokeMethod<String>('takeInitialUri');

  Future<void> _handle(MethodCall call) async {
    if (call.method == 'open') _uris.add(call.arguments as String);
  }
}
