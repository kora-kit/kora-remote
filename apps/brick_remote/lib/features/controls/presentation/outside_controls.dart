import 'dart:ui';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/controls/data/controls_providers.dart';
import 'package:brick_remote/features/controls/domain/outside_control.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/devices_repository.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'outside_controls.g.dart';

@Riverpod(keepAlive: true)
AppLocalizations controlsText(Ref ref) {
  final locale = PlatformDispatcher.instance.locale;
  return AppLocalizations.delegate.isSupported(locale)
      ? lookupAppLocalizations(locale)
      : lookupAppLocalizations(const Locale('en'));
}

@Riverpod(keepAlive: true)
OutsideControls outsideControls(Ref ref) => OutsideControls(
  ref.watch(devicesRepositoryProvider),
  ref.watch(controlSurfaceProvider),
  ref.watch(controlsTextProvider),
);

class OutsideControls {
  new(this._devices, this._surface, this._l10n);

  final DevicesRepository _devices;
  final ControlSurface _surface;
  final AppLocalizations _l10n;

  ControlView get _none => ControlView(title: _l10n.controlNoDevice, keys: {});

  Future<void> showDevice(String id, ConnectionReady connection) async {
    if (await _devices.lastUsed() != id) return;
    final devices = switch (await _devices.list()) {
      Ok(:final value) => value,
      Err() => null,
    };
    final device = devices?.where((device) => device.id == id).firstOrNull;
    if (device == null) return;
    await _surface.show(
      ControlView(
        title: device.name,
        keys: {
          for (final key in controlKeys)
            if (connection.keys.contains(key)) key,
        },
      ),
    );
  }

  Future<void> refresh() async {
    if (await _devices.lastUsed() == null) await _surface.show(_none);
  }

  Future<void> press(Uri? uri) async {
    final key = pressedKey(uri);
    if (key == null) return;
    final id = await _devices.lastUsed();
    final shown = await _surface.current();
    if (id == null || shown == null) {
      await _surface.show(_none);
      return;
    }
    if (!shown.keys.contains(key)) {
      await _surface.show(
        ControlView(
          title: shown.title,
          keys: shown.keys,
          status: _l10n.controlKeyMissing,
        ),
      );
      return;
    }
    final result = await _devices.press(id, key);
    await _surface.show(
      ControlView(
        title: shown.title,
        keys: shown.keys,
        status: switch (result) {
          Ok() => null,
          Err(:final failure) => _l10n.deviceFailure(failure),
        },
      ),
    );
  }
}
