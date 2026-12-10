import 'dart:io';

import 'package:flutter/services.dart';
import 'package:kora_remote/features/devices/domain/local_network.dart';

class PlatformLocalNetwork implements LocalNetwork {
  const new();

  static const _channel = MethodChannel('app.korakit.remote/network');

  Future<T?> _call<T>(String method) async {
    if (!Platform.isAndroid) return null;
    try {
      return await _channel.invokeMethod<T>(method);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static NetworkAccess _access(String? name) => switch (name) {
    'granted' => NetworkAccess.granted,
    'ask' => NetworkAccess.ask,
    'denied' => NetworkAccess.denied,
    _ => NetworkAccess.notRequired,
  };

  @override
  Future<NetworkAccess> access() async => _access(await _call('access'));

  @override
  Future<NetworkAccess> request() async => _access(await _call('request'));

  @override
  Future<void> openSettings() => _call<void>('openSettings');

  @override
  Future<void> beginSearch() => _call<bool>('beginSearch');

  @override
  Future<void> endSearch() => _call<void>('endSearch');
}
