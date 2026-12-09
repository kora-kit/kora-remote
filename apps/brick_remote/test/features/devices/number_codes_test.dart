import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/remote_key_text.dart';
import 'package:brick_remote/features/infrared/data/memory_infrared_repository.dart';
import 'package:brick_remote/features/infrared/domain/number_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

const _good = '0000 006D 0001 0000 0010 0010';
const _far = '0000 0040 0001 0000 0010 0010';
const _broken = '0000 006D 0001 0000 0010 00X0';

Future<MemoryInfraredRepository> _openCodes(WidgetTester tester) async {
  final devices = MemoryDevicesRepository();
  final infrared = MemoryInfraredRepository(devices)
    ..checks[_far] = const NumberCodeReady(
      carrierHz: 64000,
      unsendable: DeviceFailureKind.carrierOutOfRange,
    )
    ..checks[_broken] = const NumberCodeInvalid(5)
    ..checks['0100 006D'] = const NumberCodeUnsupported();
  await pumpApp(tester, devices, infrared: infrared);
  await tester.tap(find.text(l10n.devicesAddMenu));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.devicesAddInfrared));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.irEnterCodes));
  await tester.pumpAndSettle();
  return infrared;
}

Future<void> _enter(WidgetTester tester, RemoteKey? key, String text) async {
  if (key != null) {
    await tester.tap(find.textContaining(l10n.irCodeKey('')));
    await tester.pumpAndSettle();
    final choice = find.text(l10n.remoteKey(key)).last;
    await tester.scrollUntilVisible(
      choice,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(choice);
    await tester.pumpAndSettle();
  }
  await tester.enterText(find.byType(TextField).first, text);
  await tester.tap(find.text(l10n.irCodeAdd));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a bad code names its group and is not added', (tester) async {
    await _openCodes(tester);
    await _enter(tester, null, _broken);
    expect(find.text(l10n.irCodeInvalid(6)), findsOneWidget);
    expect(find.text(l10n.irCodesEmpty), findsOneWidget);
    await _enter(tester, null, '0100 006D');
    expect(find.text(l10n.irCodeUnsupported), findsOneWidget);
    expect(find.text(l10n.irCodesEmpty), findsOneWidget);
  });

  testWidgets('each added code shows whether this phone can send it', (
    tester,
  ) async {
    await _openCodes(tester);
    await _enter(tester, null, _good);
    await _enter(tester, RemoteKey.mute, _far);
    expect(find.text(l10n.irCodeSendable), findsOneWidget);
    expect(find.text(l10n.failureCarrierOutOfRange), findsOneWidget);
    await tester.tap(find.text(l10n.irCodeRemove).last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.failureCarrierOutOfRange), findsNothing);
  });

  testWidgets('saved codes become a code set to test and save as a device', (
    tester,
  ) async {
    final infrared = await _openCodes(tester);
    await _enter(tester, null, _good);
    await _enter(tester, null, _good);
    final save = find.text(l10n.irCodesSave);
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(infrared.created.single.single.key, RemoteKey.powerToggle);
    expect(find.text(l10n.irSendableCount(1, 1)), findsOneWidget);
    expect(find.text(l10n.irCodesDefaultName), findsOneWidget);
  });
}
