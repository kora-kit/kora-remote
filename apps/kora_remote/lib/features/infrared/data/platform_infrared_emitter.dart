import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:kora_remote/features/infrared/domain/infrared_emitter.dart';

class PlatformInfraredEmitter implements InfraredEmitter {
  const new();

  static const _channel = MethodChannel('app.korakit.remote/infrared');

  @override
  Future<List<CarrierRange>?> ranges() async {
    if (!Platform.isAndroid) return null;
    try {
      final ranges = await _channel.invokeListMethod<List<Object?>>('ranges');
      if (ranges == null) return null;
      return [
        for (final range in ranges)
          if (range case [final int min, final int max])
            CarrierRange(minHz: min, maxHz: max),
      ];
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> transmit(int carrierHz, List<int> pattern) async {
    try {
      return await _channel.invokeMethod<bool>('transmit', {
            'carrierHz': carrierHz,
            'pattern': Int32List.fromList(pattern),
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
