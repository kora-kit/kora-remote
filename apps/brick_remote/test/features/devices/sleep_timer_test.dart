import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/sleep/data/memory_screen_awake.dart';
import 'package:brick_remote/features/sleep/data/memory_sleep_timer_repository.dart';
import 'package:brick_remote/features/sleep/domain/sleep_timer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

Future<MemoryDevicesRepository> _openRemote(
  WidgetTester tester,
  MemorySleepTimerRepository sleep, {
  MemoryScreenAwake? awake,
  bool infrared = false,
}) async {
  tester.view
    ..physicalSize = const Size(800, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository =
      MemoryDevicesRepository(
          keys: const {RemoteKey.powerOff, RemoteKey.select},
        )
        ..devices.add(lounge)
        ..paired.add('lounge');
  if (infrared) {
    repository.connection = const ConnectionReady({
      RemoteKey.powerOff,
      RemoteKey.select,
    }, infrared: true);
  }
  await pumpApp(tester, repository, sleep: sleep, awake: awake);
  await tester.tap(find.text('Lounge'));
  await tester.pumpAndSettle();
  return repository;
}

Future<void> _start(WidgetTester tester) async {
  await tester.tap(find.text(l10n.sleepOpen));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.sleepMinutes(15)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a preset starts the timer and the remote shows when it ends', (
    tester,
  ) async {
    final sleep = MemorySleepTimerRepository();
    await _openRemote(tester, sleep);
    await tester.tap(find.text(l10n.sleepOpen));
    await tester.pumpAndSettle();
    expect(find.text(l10n.sleepKeepOpen), findsOneWidget);
    await tester.tap(find.text(l10n.sleepMinutes(30)));
    await tester.pumpAndSettle();
    expect(sleep.sets, [('lounge', 30)]);
    expect(find.text(l10n.sleepCancel), findsOneWidget);
    await tester.tap(find.text(l10n.sleepCancel));
    await tester.pumpAndSettle();
    expect(sleep.states, isEmpty);
    expect(find.text(l10n.sleepCancel), findsNothing);
  });

  testWidgets('a custom time outside 1 to 240 minutes is not sent', (
    tester,
  ) async {
    final sleep = MemorySleepTimerRepository();
    await _openRemote(tester, sleep);
    await tester.tap(find.text(l10n.sleepOpen));
    await tester.pumpAndSettle();
    final field = find.widgetWithText(TextField, l10n.sleepCustomLabel);
    await tester.enterText(field, '241');
    await tester.tap(find.text(l10n.sleepStartCustom));
    await tester.pumpAndSettle();
    expect(sleep.sets, isEmpty);
    await tester.enterText(field, '120');
    await tester.tap(find.text(l10n.sleepStartCustom));
    await tester.pumpAndSettle();
    expect(sleep.sets, [('lounge', 120)]);
  });

  testWidgets('a refused timer explains why and keeps the sheet open', (
    tester,
  ) async {
    final sleep = MemorySleepTimerRepository()
      ..setFailure = const DeviceKnownFailure(DeviceFailureKind.asleep);
    await _openRemote(tester, sleep);
    await tester.tap(find.text(l10n.sleepOpen));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.sleepMinutes(15)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.sleepKeepOpen), findsOneWidget);
    expect(find.text(l10n.sleepCancel), findsNothing);
  });

  testWidgets('a device without a power-off key offers no timer', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()
      ..devices.add(lounge)
      ..paired.add('lounge');
    await pumpApp(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.sleepOpen), findsNothing);
  });

  testWidgets('a timer that ended while the app was closed is reported once', (
    tester,
  ) async {
    final sleep = MemorySleepTimerRepository()
      ..states['lounge'] = const SleepAppClosed();
    await _openRemote(tester, sleep);
    expect(find.text(l10n.sleepAppClosed), findsOneWidget);
    await tester.tap(find.text(l10n.sleepDismiss));
    await tester.pumpAndSettle();
    expect(find.text(l10n.sleepAppClosed), findsNothing);
    expect(sleep.states, isEmpty);
  });

  testWidgets('an infrared timer keeps the screen on and sends power off '
      'once when it ends', (tester) async {
    final sleep = MemorySleepTimerRepository()..byApp = true;
    final awake = MemoryScreenAwake();
    final devices = await _openRemote(
      tester,
      sleep,
      awake: awake,
      infrared: true,
    );
    await _start(tester);
    expect(awake.awake, isTrue);
    await tester.pump(const Duration(minutes: 15));
    await tester.pumpAndSettle();
    expect(devices.pressed, [('lounge', RemoteKey.powerOff)]);
    expect(find.text(l10n.sleepSent), findsOneWidget);
    expect(awake.awake, isFalse);
  });

  testWidgets('leaving the app ends a running timer without sending', (
    tester,
  ) async {
    final sleep = MemorySleepTimerRepository()..byApp = true;
    final devices = await _openRemote(tester, sleep, infrared: true);
    await _start(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(sleep.finished.single.$2, isA<SleepEndLeft>());
    expect(find.text(l10n.sleepAppClosed), findsOneWidget);
    await tester.pump(const Duration(minutes: 15));
    expect(devices.pressed, isEmpty);
  });

  testWidgets('closing the remote ends a running timer without sending', (
    tester,
  ) async {
    final sleep = MemorySleepTimerRepository();
    await _openRemote(tester, sleep);
    await _start(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(sleep.finished.single.$2, isA<SleepEndLeft>());
  });
}
