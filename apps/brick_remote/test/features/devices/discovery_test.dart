import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _bedroom = Candidate(
  identity: 'uuid-bedroom',
  address: '192.168.1.40',
  name: 'Bedroom TV',
  saved: false,
);

Future<void> _openSearch(WidgetTester tester, MemoryDevicesRepository r) async {
  await pumpApp(tester, r);
  await tester.tap(find.text(l10n.devicesFind));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('picking a found TV saves it and opens pairing', (tester) async {
    final repository = MemoryDevicesRepository()
      ..discoveryEvents = const [
        CandidateFound(_bedroom),
        DiscoveryFinished(others: 0, limitReached: false),
      ];
    await _openSearch(tester, repository);
    await tester.tap(find.text('Bedroom TV'));
    await tester.pumpAndSettle();
    expect(repository.devices.single.address, '192.168.1.40');
    expect(find.text(l10n.remotePairTitle), findsOneWidget);
  });

  testWidgets('a TV that is already saved cannot be added twice', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()
      ..discoveryEvents = [
        CandidateFound(_bedroom.copyWith(saved: true)),
        const DiscoveryFinished(others: 0, limitReached: false),
      ];
    await _openSearch(tester, repository);
    expect(find.text(l10n.discoveryAlreadySaved), findsOneWidget);
    await tester.tap(find.text('Bedroom TV'));
    await tester.pumpAndSettle();
    expect(repository.devices, isEmpty);
  });

  testWidgets('finding nothing suggests checking the TV and counts others', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()
      ..discoveryEvents = const [
        DiscoveryFinished(others: 3, limitReached: false),
      ];
    await _openSearch(tester, repository);
    expect(find.text(l10n.discoveryNoneTitle), findsOneWidget);
    expect(find.text(l10n.discoveryOthers(3)), findsOneWidget);
    expect(find.text(l10n.discoveryManual), findsOneWidget);
  });

  testWidgets('a denied local network says so and keeps manual add', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()
      ..discoveryEvents = const [
        DiscoveryFailed(
          DeviceKnownFailure(DeviceFailureKind.localNetworkDenied),
        ),
      ];
    await _openSearch(tester, repository);
    expect(find.text(l10n.failureLocalNetworkDenied), findsOneWidget);
    expect(find.text(l10n.discoveryNoneTitle), findsNothing);
    expect(find.text(l10n.discoveryManual), findsOneWidget);
  });
}
