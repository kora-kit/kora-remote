import 'dart:typed_data';

import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/bridge_family.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/infrared/data/memory_infrared_repository.dart';
import 'package:brick_remote/features/infrared/domain/code_file_source.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/sleep/data/memory_sleep_timer_repository.dart';
import 'package:brick_remote/features/sleep/domain/sleep_timer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

const _looks = [
  Look(),
  Look(dark: true),
  Look(textScale: 2),
  Look(rtl: true),
  Look(dark: true, textScale: 2, rtl: true),
];

Future<void> _meetsGuidelines(WidgetTester tester, Look look) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  if (look.textScale == 1) {
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }
}

MemoryDevicesRepository _withLounge() =>
    MemoryDevicesRepository(keys: RemoteKey.values.toSet())
      ..devices.add(lounge)
      ..paired.add('lounge');

void main() {
  for (final look in _looks) {
    group('$look', () {
      testWidgets('the empty device list', (tester) async {
        await pumpApp(tester, MemoryDevicesRepository(), look: look);
        expect(find.text(l10n.devicesEmptyTitle), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('the device list', (tester) async {
        await pumpApp(tester, _withLounge(), look: look);
        expect(find.text('Lounge'), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('the remote with every key', (tester) async {
        final repository = _withLounge()
          ..connection = ConnectionReady(
            RemoteKey.values.toSet(),
            text: true,
            apps: true,
            inputs: true,
          );
        await pumpApp(tester, repository, look: look);
        await tester.tap(find.text('Lounge'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.keySelect), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('the touchpad', (tester) async {
        await pumpApp(tester, _withLounge(), look: look);
        await tester.tap(find.text('Lounge'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.remoteModeTouchpad));
        await tester.pumpAndSettle();
        expect(find.text(l10n.remoteTouchpadHint), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('arranging keys', (tester) async {
        await pumpApp(tester, _withLounge(), look: look);
        await tester.tap(find.text('Lounge'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.layoutEdit));
        await tester.pumpAndSettle();
        expect(find.text(l10n.layoutShown), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('settings and privacy', (tester) async {
        await pumpApp(tester, MemoryDevicesRepository(), look: look);
        await tester.tap(find.text(l10n.settingsOpen));
        await tester.pumpAndSettle();
        await _meetsGuidelines(tester, look);
        await tester.tap(find.text(l10n.privacyTitle));
        await tester.pumpAndSettle();
        await _meetsGuidelines(tester, look);
      });

      testWidgets('what will work', (tester) async {
        await pumpApp(tester, MemoryDevicesRepository(), look: look);
        await tester.tap(find.text(l10n.compatOpen));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.familySonyBravia));
        await tester.pumpAndSettle();
        expect(find.text(l10n.compatRouteNetwork), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('the sleep timer', (tester) async {
        final repository = _withLounge()
          ..connection = const ConnectionReady({
            RemoteKey.powerOff,
            RemoteKey.select,
          });
        final sleep = MemorySleepTimerRepository()
          ..states['lounge'] = SleepRunning(DateTime.utc(2026, 12, 9, 22));
        await pumpApp(tester, repository, sleep: sleep, look: look);
        await tester.tap(find.text('Lounge'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.sleepCancel), findsOneWidget);
        await _meetsGuidelines(tester, look);
        await tester.tap(find.text(l10n.sleepOpen));
        await tester.pumpAndSettle();
        await _meetsGuidelines(tester, look);
      });

      testWidgets('a sleeping TV', (tester) async {
        final repository = _withLounge()
          ..connection = const ConnectionAsleep(canWake: true);
        await pumpApp(tester, repository, look: look);
        await tester.tap(find.text('Lounge'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.remoteWake), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('pairing', (tester) async {
        final repository = MemoryDevicesRepository()..devices.add(lounge);
        await pumpApp(tester, repository, look: look);
        await tester.tap(find.text('Lounge'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.remotePairTitle), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('streaming device setup', (tester) async {
        await pumpApp(tester, MemoryDevicesRepository(), look: look);
        await tester.tap(find.text(l10n.devicesAddMenu));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.devicesAddBridge));
        await tester.pumpAndSettle();
        await _meetsGuidelines(tester, look);
        await tester.scrollUntilVisible(
          find.text(l10n.bridgeRiskConfirm),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.text(l10n.bridgeRiskConfirm));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.bridgeRiskConfirm));
        await tester.pumpAndSettle();
        expect(find.text(l10n.bridgeStepsTitle), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('accepting on a streaming device', (tester) async {
        final repository = MemoryDevicesRepository()
          ..devices.add(
            const SavedDevice(
              id: 'den',
              name: 'Den',
              address: '1',
              bridge: true,
            ),
          )
          ..bridgePorts['den'] = (BridgeFamily.fireTv, 5555);
        await pumpApp(tester, repository, look: look);
        await tester.tap(find.text('Den'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.bridgeAcceptTitle), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('search results', (tester) async {
        final repository = MemoryDevicesRepository()
          ..discoveryEvents = const [
            CandidateFound(
              Candidate(
                identity: 'a',
                address: '192.168.1.40',
                name: 'Bedroom TV',
                saved: false,
              ),
            ),
            DiscoveryFinished(others: 2, limitReached: true),
          ];
        await pumpApp(tester, repository, look: look);
        await tester.tap(find.text(l10n.devicesFind));
        await tester.pumpAndSettle();
        expect(find.text('Bedroom TV'), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('trying the bundled code sets', (tester) async {
        final devices = MemoryDevicesRepository();
        final infrared = MemoryInfraredRepository(devices)
          ..bundled = const {
            DeviceKind.projector: [
              CodeCandidate(
                codeSet: CodeSet(
                  id: 'bundled:one',
                  name: 'Projector set 1',
                  source: '',
                  licence: 'CC0-1.0',
                  codes: [IrCode(key: RemoteKey.powerToggle)],
                ),
                testKey: RemoteKey.powerToggle,
                verified: false,
              ),
            ],
          };
        await pumpApp(tester, devices, infrared: infrared, look: look);
        await tester.tap(find.text(l10n.devicesAddMenu));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.devicesAddInfrared));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(l10n.irFindCodes),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.text(l10n.irFindCodes));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.irFindCodes));
        await tester.pumpAndSettle();
        await _meetsGuidelines(tester, look);
        await tester.tap(find.text(l10n.kindProjector));
        await tester.pumpAndSettle();
        expect(find.textContaining(l10n.irCandidateUnverified), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('infrared setup after import', (tester) async {
        final devices = MemoryDevicesRepository();
        final infrared = MemoryInfraredRepository(devices)
          ..outcome = const CodeSetImported(
            CodeSet(
              id: 'set',
              name: 'Fan',
              source: '',
              licence: '',
              codes: [
                IrCode(key: RemoteKey.powerToggle),
                IrCode(key: RemoteKey.mute),
              ],
            ),
          );
        await pumpApp(
          tester,
          devices,
          infrared: infrared,
          files: FixedCodeFile(PickedBytes(Uint8List(1))),
          look: look,
        );
        await tester.tap(find.text(l10n.devicesAddMenu));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.devicesAddInfrared));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(l10n.irChooseFile));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.irChooseFile));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.keyMute));
        await tester.pumpAndSettle();
        expect(find.text(l10n.irTestYes), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });

      testWidgets('entering number codes', (tester) async {
        final devices = MemoryDevicesRepository();
        await pumpApp(
          tester,
          devices,
          infrared: MemoryInfraredRepository(devices),
          look: look,
        );
        await tester.tap(find.text(l10n.devicesAddMenu));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.devicesAddInfrared));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(l10n.irEnterCodes),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.irEnterCodes));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, '0000 006D');
        await tester.ensureVisible(find.text(l10n.irCodeAdd));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.irCodeAdd));
        await tester.pumpAndSettle();
        expect(find.text(l10n.irCodeSendable), findsOneWidget);
        await _meetsGuidelines(tester, look);
      });
    });
  }
}
