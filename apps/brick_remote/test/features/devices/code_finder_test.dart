import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/infrared/data/memory_infrared_repository.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

CodeCandidate _set(String id, {bool verified = false}) => CodeCandidate(
  codeSet: CodeSet(
    id: 'bundled:$id',
    name: id,
    source: 'Our own set',
    licence: 'CC0-1.0',
    codes: const [
      IrCode(key: RemoteKey.powerToggle),
      IrCode(key: RemoteKey.volumeUp),
    ],
  ),
  testKey: RemoteKey.powerToggle,
  verified: verified,
);

Future<(MemoryDevicesRepository, MemoryInfraredRepository)> _openFinder(
  WidgetTester tester,
  Map<DeviceKind, List<CodeCandidate>> bundled,
) async {
  final devices = MemoryDevicesRepository();
  final infrared = MemoryInfraredRepository(devices)
    ..emitter = true
    ..bundled = bundled;
  await pumpApp(tester, devices, infrared: infrared);
  await tester.tap(find.text(l10n.devicesAddMenu));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.devicesAddInfrared));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(l10n.irFindCodes));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.irFindCodes));
  await tester.pumpAndSettle();
  return (devices, infrared);
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

Future<void> _testPowerAndAnswer(WidgetTester tester, String answer) async {
  await _tap(tester, l10n.keyPowerToggle);
  await _tap(tester, answer);
}

void main() {
  testWidgets('the first proposed set says it is unverified and which key to '
      'try', (tester) async {
    await _openFinder(tester, {
      DeviceKind.projector: [_set('one'), _set('two')],
    });
    await _tap(tester, l10n.kindProjector);
    expect(find.textContaining(l10n.irCandidateUnverified), findsOneWidget);
    expect(find.textContaining(l10n.irCandidateOf(1, 2)), findsOneWidget);
  });

  testWidgets('a set that does nothing moves on to the next one', (
    tester,
  ) async {
    await _openFinder(tester, {
      DeviceKind.projector: [_set('one'), _set('two')],
    });
    await _tap(tester, l10n.kindProjector);
    await _testPowerAndAnswer(tester, l10n.irTestNo);
    await _tap(tester, l10n.irNextSet);
    expect(find.textContaining(l10n.irCandidateOf(2, 2)), findsOneWidget);
  });

  testWidgets('after the last set the app offers a file or number codes and '
      'saved nothing', (tester) async {
    final (devices, _) = await _openFinder(tester, {
      DeviceKind.projector: [_set('one')],
    });
    await _tap(tester, l10n.kindProjector);
    await _testPowerAndAnswer(tester, l10n.irTestNo);
    await _tap(tester, l10n.irNextSet);
    expect(find.text(l10n.irNoMatchTitle), findsOneWidget);
    expect(find.text(l10n.irEnterCodes), findsOneWidget);
    expect(devices.devices, isEmpty);
  });

  testWidgets('a kind without sets goes straight to the alternatives', (
    tester,
  ) async {
    await _openFinder(tester, {
      DeviceKind.projector: [_set('one')],
    });
    await _tap(tester, l10n.kindTv);
    expect(find.text(l10n.irNoMatchTitle), findsOneWidget);
  });

  testWidgets('a set that responds is saved as a device', (tester) async {
    final (devices, infrared) = await _openFinder(tester, {
      DeviceKind.projector: [_set('one')],
    });
    await _tap(tester, l10n.kindProjector);
    await _testPowerAndAnswer(tester, l10n.irTestYes);
    expect(infrared.tested, [RemoteKey.powerToggle]);
    await tester.enterText(
      find.widgetWithText(TextField, l10n.addDeviceNameLabel),
      'Beamer',
    );
    await _tap(tester, l10n.irSave);
    expect(devices.devices.single.name, 'Beamer');
  });
}
