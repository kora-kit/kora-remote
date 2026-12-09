import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

Future<void> _addTv(WidgetTester tester, String address) async {
  await tester.tap(find.text(l10n.devicesAddMenu));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.devicesAdd));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextField, l10n.addDeviceAddressLabel),
    address,
  );
  await tester.enterText(
    find.widgetWithText(TextField, l10n.addDeviceNameLabel),
    'Lounge',
  );
  await tester.tap(find.text(l10n.addDeviceSubmit));
  await tester.pumpAndSettle();
}

Future<void> _pair(WidgetTester tester, String secret) async {
  await tester.enterText(
    find.widgetWithText(TextField, l10n.remotePairKeyLabel),
    secret,
  );
  await tester.tap(find.text(l10n.remotePairSubmit));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with no TVs saved the list invites adding one', (tester) async {
    await pumpApp(tester, MemoryDevicesRepository());
    expect(find.text(l10n.devicesEmptyTitle), findsOneWidget);
  });

  testWidgets('adding a TV opens its remote, which asks for the key', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository();
    await pumpApp(tester, repository);
    await _addTv(tester, '192.168.1.20');
    expect(repository.devices.single.name, 'Lounge');
    expect(find.text(l10n.remotePairTitle), findsOneWidget);
  });

  testWidgets('an address off the home network is explained and not saved', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository();
    await pumpApp(tester, repository);
    await _addTv(tester, '8.8.8.8');
    expect(find.text(l10n.failureNotLocalAddress), findsOneWidget);
    expect(repository.devices, isEmpty);
  });

  testWidgets('a wrong key is refused and the right key shows the buttons', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()..devices.add(lounge);
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    await _pair(tester, '0000');
    expect(find.text(l10n.failureWrongSecret), findsOneWidget);
    await _pair(tester, '4321');
    expect(find.text(l10n.keySelect), findsOneWidget);
    expect(find.text(l10n.keyMute), findsNothing);
    await tester.tap(find.text(l10n.keySelect));
    await tester.pumpAndSettle();
    expect(repository.pressed, [('lounge', RemoteKey.select)]);
  });

  testWidgets('a failed press is shown without leaving the remote', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()
      ..devices.add(lounge)
      ..paired.add('lounge');
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    repository.failure = const DeviceKnownFailure(
      DeviceFailureKind.controlDisabled,
    );
    await tester.tap(find.text(l10n.keyVolumeUp));
    await tester.pumpAndSettle();
    expect(find.text(l10n.failureControlDisabled), findsOneWidget);
    expect(find.text(l10n.keySelect), findsOneWidget);
  });

  testWidgets('the remote says it is connected only once the TV answers', (
    tester,
  ) async {
    final connected = find.text(l10n.remoteConnected.toUpperCase());
    final repository = MemoryDevicesRepository()
      ..devices.add(lounge)
      ..paired.add('lounge')
      ..connection = const ConnectionUnreachable();
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    expect(connected, findsNothing);
    repository.connection = null;
    await tester.tap(find.text(l10n.remoteRetry));
    await tester.pumpAndSettle();
    expect(connected, findsOneWidget);
  });

  testWidgets('an unreachable TV says so and retry reconnects', (tester) async {
    final repository = MemoryDevicesRepository()
      ..devices.add(lounge)
      ..connection = const ConnectionUnreachable();
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.remoteUnreachableTitle), findsOneWidget);
    repository.connection = null;
    await tester.tap(find.text(l10n.remoteRetry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.remotePairTitle), findsOneWidget);
  });

  testWidgets('a locked store is explained on the list', (tester) async {
    final repository = MemoryDevicesRepository()
      ..failure = const DeviceKnownFailure(DeviceFailureKind.locked);
    await pumpApp(tester, repository);
    expect(find.text(l10n.failureLocked), findsOneWidget);
  });

  testWidgets('removing a TV asks first and then drops it from the list', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()..devices.add(lounge);
    await pumpApp(tester, repository);
    await tester.tap(find.text(l10n.devicesRemove));
    await tester.pumpAndSettle();
    expect(find.text(l10n.devicesRemoveConfirm('Lounge')), findsOneWidget);
    await tester.tap(find.text(l10n.devicesRemove).last);
    await tester.pumpAndSettle();
    expect(repository.devices, isEmpty);
    expect(find.text(l10n.devicesEmptyTitle), findsOneWidget);
  });

  testWidgets('a sleeping TV that can be woken is woken from the remote', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()
      ..devices.add(lounge)
      ..paired.add('lounge')
      ..connection = const ConnectionUnreachable(canWake: true);
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.remoteWake));
    await tester.pumpAndSettle();
    expect(repository.events, contains('wake'));
    expect(find.text(l10n.keySelect), findsOneWidget);
  });

  testWidgets('a TV that does not wake says how to fix it', (tester) async {
    final repository = MemoryDevicesRepository()
      ..devices.add(lounge)
      ..paired.add('lounge')
      ..connection = const ConnectionAsleep(canWake: true)
      ..wakeOutcome = WakeOutcome.gaveUp;
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.remoteWake));
    await tester.pumpAndSettle();
    expect(find.text(l10n.remoteWakeGaveUp), findsOneWidget);
  });

  testWidgets('a TV that cannot be woken offers only retry', (tester) async {
    final repository = MemoryDevicesRepository()
      ..devices.add(lounge)
      ..connection = const ConnectionAsleep();
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.remoteWake), findsNothing);
    expect(find.text(l10n.remoteRetry), findsOneWidget);
  });
}
