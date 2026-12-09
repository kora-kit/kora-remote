import 'dart:typed_data';

import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/infrared/data/memory_infrared_repository.dart';
import 'package:brick_remote/features/infrared/domain/code_file_source.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

const _fan = CodeSet(
  id: 'fan-codes',
  name: 'Fan',
  source: 'My own remote',
  licence: 'CC0-1.0',
  codes: [
    IrCode(key: RemoteKey.powerToggle),
    IrCode(key: RemoteKey.mute),
    IrCode(
      key: RemoteKey.select,
      unsendable: DeviceFailureKind.carrierOutOfRange,
    ),
  ],
);

final _file = PickedBytes(Uint8List.fromList([1, 2, 3]));

Future<MemoryInfraredRepository> _openSetup(
  WidgetTester tester, {
  CodeSetImport outcome = const CodeSetImported(_fan),
  PickedCodeFile? picked,
}) async {
  final devices = MemoryDevicesRepository();
  final infrared = MemoryInfraredRepository(devices)
    ..outcome = outcome
    ..emitter = true;
  await pumpApp(
    tester,
    devices,
    infrared: infrared,
    files: FixedCodeFile(picked ?? _file),
  );
  await tester.tap(find.text(l10n.devicesAddMenu));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.devicesAddInfrared));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.irChooseFile));
  await tester.pumpAndSettle();
  return infrared;
}

void main() {
  testWidgets('a phone without an emitter does not offer infrared', (
    tester,
  ) async {
    await pumpApp(tester, MemoryDevicesRepository());
    await tester.tap(find.text(l10n.devicesAddMenu));
    await tester.pumpAndSettle();
    expect(find.text(l10n.devicesAdd), findsOneWidget);
    expect(find.text(l10n.devicesAddInfrared), findsNothing);
  });

  testWidgets('an imported set shows what it can send and why not', (
    tester,
  ) async {
    await _openSetup(tester);
    expect(find.text(l10n.irSendableCount(2, 3)), findsOneWidget);
    expect(find.text(l10n.failureCarrierOutOfRange), findsOneWidget);
  });

  testWidgets('a test press sends once and asks whether the device reacted', (
    tester,
  ) async {
    final infrared = await _openSetup(tester);
    await tester.tap(find.text(l10n.keyMute));
    await tester.pumpAndSettle();
    expect(infrared.tested, [RemoteKey.mute]);
    expect(infrared.devices.devices, isEmpty);
    await tester.tap(find.text(l10n.irTestNo));
    await tester.pumpAndSettle();
    expect(find.text(l10n.irTestNothing), findsOneWidget);
    expect(find.text(l10n.irChooseAnother), findsOneWidget);
  });

  testWidgets('saving opens the new device remote with its keys', (
    tester,
  ) async {
    final infrared = await _openSetup(tester);
    infrared.devices.connection = const ConnectionReady({
      RemoteKey.powerToggle,
      RemoteKey.mute,
    }, infrared: true);
    await tester.scrollUntilVisible(
      find.text(l10n.irSave),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(l10n.irSave));
    await tester.pumpAndSettle();
    expect(infrared.devices.devices.single.name, 'Fan');
    expect(find.text(l10n.keyMute), findsOneWidget);
    expect(find.text(l10n.remoteForget), findsNothing);
  });

  testWidgets('a bad file names the code and field and imports nothing', (
    tester,
  ) async {
    await _openSetup(
      tester,
      outcome: const CodeSetInvalid(code: 1, field: 'command'),
    );
    expect(find.text(l10n.irFileInvalidCode(2, 'command')), findsOneWidget);
    expect(find.text(l10n.irChooseFile), findsOneWidget);
  });

  testWidgets('a file over the size limit is refused before import', (
    tester,
  ) async {
    final infrared = await _openSetup(tester, picked: const PickTooLarge());
    expect(find.text(l10n.irFileTooLarge), findsOneWidget);
    expect(infrared.imported, isEmpty);
  });
}
