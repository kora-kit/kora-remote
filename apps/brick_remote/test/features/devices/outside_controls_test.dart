import 'package:brick_remote/features/controls/data/memory_control_surface.dart';
import 'package:brick_remote/features/controls/domain/outside_control.dart';
import 'package:brick_remote/features/controls/presentation/outside_controls.dart';
import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/devices_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

const Set<RemoteKey> _keys = {
  RemoteKey.powerToggle,
  RemoteKey.volumeUp,
  RemoteKey.volumeDown,
  RemoteKey.select,
};

(MemoryDevicesRepository, MemoryControlSurface, OutsideControls) _rig() {
  final devices = MemoryDevicesRepository(keys: _keys)
    ..devices.add(lounge)
    ..paired.add('lounge')
    ..lastOpened = 'lounge';
  final surface = MemoryControlSurface();
  return (devices, surface, OutsideControls(devices, surface, l10n));
}

void main() {
  test('showing the last used device offers only its control keys', () async {
    final (_, surface, controls) = _rig();
    await controls.showDevice('lounge', const ConnectionReady(_keys));
    final shown = surface.shown.single;
    expect(shown.title, 'Lounge');
    expect(shown.keys, {
      RemoteKey.powerToggle,
      RemoteKey.volumeUp,
      RemoteKey.volumeDown,
    });
  });

  test('a device that is not the last used one is not shown', () async {
    final (devices, surface, controls) = _rig();
    devices.lastOpened = 'other';
    await controls.showDevice('lounge', const ConnectionReady(_keys));
    expect(surface.shown, isEmpty);
  });

  test(
    'a press sends through the same repository and clears the status',
    () async {
      final (devices, surface, controls) = _rig();
      await controls.showDevice('lounge', const ConnectionReady(_keys));
      await controls.press(controlPress(RemoteKey.volumeUp));
      expect(devices.pressed, [('lounge', RemoteKey.volumeUp)]);
      expect(surface.shown.last.status, isNull);
    },
  );

  test('a failed press is shown as a failure, never as success', () async {
    final (devices, surface, controls) = _rig();
    devices.pressFailure = const DeviceKnownFailure(DeviceFailureKind.asleep);
    await controls.showDevice('lounge', const ConnectionReady(_keys));
    await controls.press(controlPress(RemoteKey.powerToggle));
    expect(surface.shown.last.status, l10n.failureAsleep);
  });

  test('a key the device lacks sends nothing and says so', () async {
    final (devices, surface, controls) = _rig();
    await controls.showDevice('lounge', const ConnectionReady(_keys));
    await controls.press(controlPress(RemoteKey.mute));
    expect(devices.pressed, isEmpty);
    expect(surface.shown.last.status, l10n.controlKeyMissing);
  });

  test('anything but a control key is ignored', () async {
    final (devices, surface, controls) = _rig();
    await controls.showDevice('lounge', const ConnectionReady(_keys));
    await controls.press(Uri.parse('brickremote://press?key=select'));
    await controls.press(Uri.parse('https://example.com/press?key=mute'));
    expect(devices.pressed, isEmpty);
    expect(surface.shown, hasLength(1));
  });

  test(
    'after the device is removed the control asks to open the app',
    () async {
      final (devices, surface, controls) = _rig();
      await controls.showDevice('lounge', const ConnectionReady(_keys));
      await devices.remove('lounge');
      await controls.refresh();
      expect(surface.shown.last.title, l10n.controlNoDevice);
      expect(surface.shown.last.keys, isEmpty);
      await controls.press(controlPress(RemoteKey.powerToggle));
      expect(devices.pressed, isEmpty);
    },
  );

  testWidgets('opening a remote publishes it to the outside controls', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository(keys: _keys)
      ..devices.add(lounge)
      ..paired.add('lounge');
    final surface = MemoryControlSurface();
    await pumpApp(tester, repository, controls: surface);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    expect(surface.shown.last.title, 'Lounge');
  });

  testWidgets('removing the last used device clears the outside controls', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository(keys: _keys)
      ..devices.add(lounge)
      ..paired.add('lounge');
    final surface = MemoryControlSurface();
    await pumpApp(tester, repository, controls: surface);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await container.read(devicesControllerProvider.notifier).remove('lounge');
    expect(surface.shown.last.title, l10n.controlNoDevice);
  });
}
