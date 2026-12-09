import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

const _gone = DeviceKnownFailure(DeviceFailureKind.unreachable);

Future<MemoryDevicesRepository> _dropWhilePressing(WidgetTester tester) async {
  final repository = MemoryDevicesRepository()
    ..devices.add(lounge)
    ..paired.add('lounge');
  await pumpApp(tester, repository);
  await tester.tap(find.text('Lounge'));
  await tester.pumpAndSettle();
  repository
    ..pressFailure = _gone
    ..connection = const ConnectionUnreachable();
  await tester.tap(find.text(l10n.keyUp));
  await tester.pump();
  return repository;
}

void main() {
  testWidgets('a dropped TV is tried three times, then shown unreachable', (
    tester,
  ) async {
    final repository = await _dropWhilePressing(tester);
    final before = repository.opens;
    await tester.pump(const Duration(seconds: 1));
    expect(repository.opens - before, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(repository.opens - before, 2);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(repository.opens - before, 3);
    expect(find.text(l10n.remoteUnreachableTitle), findsOneWidget);
    await tester.pump(const Duration(minutes: 1));
    expect(repository.opens - before, 3);
  });

  testWidgets('the remote comes back when a retry reaches the TV', (
    tester,
  ) async {
    final repository = await _dropWhilePressing(tester);
    repository
      ..nextOpens.add(const ConnectionUnreachable())
      ..connection = null
      ..pressFailure = null;
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text(l10n.keySelect), findsOneWidget);
    expect(find.text(l10n.remoteUnreachableTitle), findsNothing);
  });

  testWidgets('nothing is tried while the app is in the background', (
    tester,
  ) async {
    final repository = await _dropWhilePressing(tester);
    final before = repository.opens;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 1));
    expect(repository.opens, before);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(repository.opens - before, 1);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('a TV that now needs pairing is not tried again', (tester) async {
    final repository = await _dropWhilePressing(tester);
    final before = repository.opens;
    repository.connection = const ConnectionNeedsPairing();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(repository.opens - before, 1);
    expect(find.text(l10n.remotePairTitle), findsOneWidget);
  });

  testWidgets('a rejected press is not treated as a drop', (tester) async {
    final repository = MemoryDevicesRepository(keys: {RemoteKey.up})
      ..devices.add(lounge)
      ..paired.add('lounge');
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    final before = repository.opens;
    repository.pressFailure = const DeviceKnownFailure(
      DeviceFailureKind.rejected,
    );
    await tester.tap(find.text(l10n.keyUp));
    await tester.pump(const Duration(seconds: 10));
    expect(repository.opens, before);
  });
}
