import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/bridge_family.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

Future<void> _openSetup(WidgetTester tester) async {
  await tester.tap(find.text(l10n.devicesAddMenu));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.devicesAddBridge));
  await tester.pumpAndSettle();
}

Future<void> _confirmRisk(WidgetTester tester) async {
  await tester.ensureVisible(find.text(l10n.bridgeRiskConfirm));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.bridgeRiskConfirm));
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, {String port = '5555'}) async {
  await tester.enterText(
    find.widgetWithText(TextField, l10n.addDeviceAddressLabel),
    '192.168.1.40',
  );
  await tester.enterText(
    find.widgetWithText(TextField, l10n.bridgePortLabel),
    port,
  );
  await tester.enterText(
    find.widgetWithText(TextField, l10n.addDeviceNameLabel),
    'Den',
  );
  await tester.ensureVisible(find.text(l10n.bridgeAdd));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.bridgeAdd));
  await tester.pumpAndSettle();
}

const _den = SavedDevice(
  id: 'den',
  name: 'Den',
  address: '192.168.1.40',
  bridge: true,
);

MemoryDevicesRepository _withDen() => MemoryDevicesRepository()
  ..devices.add(_den)
  ..bridgePorts['den'] = (BridgeFamily.fireTv, 5555);

void main() {
  testWidgets('the risk is explained before any address can be entered', (
    tester,
  ) async {
    await pumpApp(tester, MemoryDevicesRepository());
    await _openSetup(tester);
    expect(find.text(l10n.bridgeRiskOthers), findsOneWidget);
    expect(find.text(l10n.bridgeTurnOff), findsOneWidget);
    expect(
      find.widgetWithText(TextField, l10n.addDeviceAddressLabel),
      findsNothing,
    );
    await _confirmRisk(tester);
    expect(
      find.widgetWithText(TextField, l10n.addDeviceAddressLabel),
      findsOneWidget,
    );
  });

  testWidgets('each family shows its own steps', (tester) async {
    await pumpApp(tester, MemoryDevicesRepository());
    await _openSetup(tester);
    await _confirmRisk(tester);
    expect(find.text(l10n.bridgeStepsFireTv), findsOneWidget);
    await tester.tap(find.text(l10n.familyGoogleTv));
    await tester.pumpAndSettle();
    expect(find.text(l10n.bridgeStepsAndroid), findsOneWidget);
  });

  testWidgets('adding a device opens its remote, which asks to accept on it', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository();
    await pumpApp(tester, repository);
    await _openSetup(tester);
    await _confirmRisk(tester);
    await tester.tap(find.text(l10n.familyAndroidTv));
    await tester.pumpAndSettle();
    await _fill(tester, port: '5560');
    expect(repository.devices.single.name, 'Den');
    expect(repository.bridgePorts.values.single, (
      BridgeFamily.androidTv,
      5560,
    ));
    expect(find.text(l10n.bridgeAcceptTitle), findsOneWidget);
    expect(find.text(l10n.remotePairKeyLabel), findsNothing);
  });

  testWidgets(
    'a port outside the debugging range is refused and nothing saved',
    (tester) async {
      final repository = MemoryDevicesRepository();
      await pumpApp(tester, repository);
      await _openSetup(tester);
      await _confirmRisk(tester);
      await _fill(tester, port: '80');
      expect(find.text(l10n.failureInvalidAddress), findsOneWidget);
      expect(repository.devices, isEmpty);
    },
  );

  testWidgets('accepting on the device opens the keypad', (tester) async {
    final repository = _withDen();
    await pumpApp(tester, repository);
    await tester.tap(find.text('Den'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.bridgeAcceptConnect));
    await tester.pumpAndSettle();
    expect(repository.paired, contains('den'));
    expect(find.text(l10n.bridgeAcceptTitle), findsNothing);
  });

  testWidgets('a prompt left unanswered says so and offers to try again', (
    tester,
  ) async {
    final repository = _withDen()
      ..approval = const DeviceKnownFailure(DeviceFailureKind.notApproved);
    await pumpApp(tester, repository);
    await tester.tap(find.text('Den'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.bridgeAcceptConnect));
    await tester.pumpAndSettle();
    expect(find.text(l10n.failureNotApproved), findsOneWidget);
    expect(find.text(l10n.bridgeAcceptConnect), findsOneWidget);
  });

  testWidgets('debugging turned off has its own state', (tester) async {
    final repository = _withDen()..connection = const ConnectionDebuggingOff();
    await pumpApp(tester, repository);
    await tester.tap(find.text('Den'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.remoteDebuggingOffTitle), findsOneWidget);
    expect(find.text(l10n.remoteUnreachableTitle), findsNothing);
  });

  testWidgets('a bridge device always shows how to turn debugging off', (
    tester,
  ) async {
    final repository = _withDen()..paired.add('den');
    await pumpApp(tester, repository);
    await tester.tap(find.text('Den'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.remoteDebuggingHelp));
    await tester.pumpAndSettle();
    expect(find.text(l10n.bridgeTurnOff), findsOneWidget);
  });

  testWidgets('a network TV paired by key shows no debugging help', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()
      ..devices.add(lounge)
      ..paired.add('lounge');
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.remoteDebuggingHelp), findsNothing);
  });
}
