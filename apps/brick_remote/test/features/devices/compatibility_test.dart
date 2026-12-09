import 'package:brick_remote/features/compatibility/data/memory_compatibility_repository.dart';
import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:brick_remote/features/infrared/data/memory_infrared_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  testWidgets('the empty list answers what works with a supported family', (
    tester,
  ) async {
    await pumpApp(tester, MemoryDevicesRepository());
    await tester.tap(find.text(l10n.compatOpen));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.familySonyBravia));
    await tester.pumpAndSettle();
    expect(find.text(l10n.compatRouteNetwork), findsOneWidget);
    expect(find.text(l10n.compatFeatureText), findsOneWidget);
    expect(find.text(l10n.compatStepRemoteControl), findsOneWidget);
    expect(find.text(l10n.compatFeatureApps), findsOneWidget);
    expect(find.text(l10n.compatWontWork), findsOneWidget);
  });

  testWidgets('a family not supported yet says so and offers no route '
      'without an emitter', (tester) async {
    final compatibility = MemoryCompatibilityRepository();
    await pumpApp(
      tester,
      MemoryDevicesRepository(),
      compatibility: compatibility,
    );
    await tester.tap(find.text(l10n.compatOpen));
    await tester.pumpAndSettle();
    expect(find.text(l10n.compatNotYet), findsOneWidget);
    await tester.tap(find.text(l10n.familyRoku));
    await tester.pumpAndSettle();
    expect(find.text(l10n.compatRouteNone), findsOneWidget);
    expect(find.text(l10n.compatGapNoEmitter), findsOneWidget);
    expect(compatibility.checked, [('roku', false)]);
  });

  testWidgets('with an emitter, an unlisted device is offered infrared', (
    tester,
  ) async {
    final devices = MemoryDevicesRepository();
    final compatibility = MemoryCompatibilityRepository();
    await pumpApp(
      tester,
      devices,
      compatibility: compatibility,
      infrared: MemoryInfraredRepository(devices),
    );
    await tester.tap(find.text(l10n.devicesAddMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.compatOpen).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.familyOther));
    await tester.pumpAndSettle();
    expect(find.text(l10n.compatRouteInfrared), findsOneWidget);
    expect(find.text(l10n.compatStepImportCodeFile), findsOneWidget);
    expect(compatibility.checked, [('other', true)]);
  });

  testWidgets('search results answer for the family they found', (
    tester,
  ) async {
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
        DiscoveryFinished(others: 0, limitReached: false),
      ];
    await pumpApp(tester, repository);
    await tester.tap(find.text(l10n.devicesFind));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.compatOpenFor(l10n.familySonyBravia)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.compatRouteNetwork), findsOneWidget);
    expect(find.text(l10n.compatChooseAnother), findsNothing);
  });
}
