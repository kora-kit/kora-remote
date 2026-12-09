import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

Future<MemoryDevicesRepository> _openRemote(WidgetTester tester) async {
  final repository = MemoryDevicesRepository()
    ..devices.add(lounge)
    ..paired.add('lounge');
  await pumpApp(tester, repository);
  await tester.tap(find.text('Lounge'));
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('holding a button holds it and lifting releases it', (
    tester,
  ) async {
    final repository = await _openRemote(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text(l10n.keyUp)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(repository.events, ['hold up', 'release up']);
    expect(repository.pressed, isEmpty);
  });

  testWidgets('leaving the remote closes the connection', (tester) async {
    final repository = await _openRemote(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(repository.events, contains('close'));
  });

  testWidgets('text warns that it is unencrypted and reaches the TV', (
    tester,
  ) async {
    final repository = await _openRemote(tester);
    await tester.tap(find.text(l10n.remoteText));
    await tester.pumpAndSettle();
    expect(find.text(l10n.textSheetNotice), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, l10n.textSheetLabel),
      'hello',
    );
    await tester.tap(find.text(l10n.textSheetSend));
    await tester.pumpAndSettle();
    expect(repository.texts, ['hello']);
    expect(find.text(l10n.textSheetNotice), findsNothing);
  });

  testWidgets('text with no text box open on the TV says so', (tester) async {
    final repository = await _openRemote(tester);
    await tester.tap(find.text(l10n.remoteText));
    await tester.pumpAndSettle();
    repository.failure = const DeviceKnownFailure(
      DeviceFailureKind.noTextField,
    );
    await tester.tap(find.text(l10n.textSheetSend));
    await tester.pumpAndSettle();
    expect(find.text(l10n.failureNoTextField), findsOneWidget);
  });

  testWidgets('an app the TV lists can be opened', (tester) async {
    final repository = await _openRemote(tester);
    await tester.tap(find.text(l10n.remoteApps));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Video'));
    await tester.pumpAndSettle();
    expect(repository.events, ['launch app:video']);
    expect(find.text(l10n.appsSheetTitle), findsNothing);
  });

  testWidgets('an app the TV cannot confirm is shown as opening', (
    tester,
  ) async {
    final repository = await _openRemote(tester)
      ..launchOutcome = LaunchOutcome.requested;
    await tester.tap(find.text(l10n.remoteApps));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Video'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.appRequested), findsOneWidget);
    expect(repository.events, ['launch app:video']);
  });

  testWidgets('an empty app list says the TV listed nothing', (tester) async {
    final repository = await _openRemote(tester);
    repository.apps = const [];
    await tester.tap(find.text(l10n.remoteApps));
    await tester.pumpAndSettle();
    expect(find.text(l10n.listedEmpty), findsOneWidget);
  });

  testWidgets('choosing an input switches the TV to it', (tester) async {
    final repository = await _openRemote(tester);
    await tester.tap(find.text(l10n.remoteInputs));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Console'));
    await tester.pumpAndSettle();
    expect(repository.events, ['input input:1']);
  });
}
