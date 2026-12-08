import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_remote/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

const _lounge = SavedDevice(
  id: 'lounge',
  name: 'Lounge',
  address: '192.168.1.20',
);

Future<void> _pump(
  WidgetTester tester,
  MemoryDevicesRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [devicesRepositoryProvider.overrideWithValue(repository)],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: BrickTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: ref.watch(appRouterProvider),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _addTv(WidgetTester tester, String address) async {
  await tester.tap(find.text(_l10n.devicesAdd));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextField, _l10n.addDeviceAddressLabel),
    address,
  );
  await tester.enterText(
    find.widgetWithText(TextField, _l10n.addDeviceNameLabel),
    'Lounge',
  );
  await tester.tap(find.text(_l10n.addDeviceSubmit));
  await tester.pumpAndSettle();
}

Future<void> _pair(WidgetTester tester, String secret) async {
  await tester.enterText(
    find.widgetWithText(TextField, _l10n.remotePairKeyLabel),
    secret,
  );
  await tester.tap(find.text(_l10n.remotePairSubmit));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with no TVs saved the list invites adding one', (tester) async {
    await _pump(tester, MemoryDevicesRepository());
    expect(find.text(_l10n.devicesEmptyTitle), findsOneWidget);
  });

  testWidgets('adding a TV opens its remote, which asks for the key', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository();
    await _pump(tester, repository);
    await _addTv(tester, '192.168.1.20');
    expect(repository.devices.single.name, 'Lounge');
    expect(find.text(_l10n.remotePairTitle), findsOneWidget);
  });

  testWidgets('an address off the home network is explained and not saved', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository();
    await _pump(tester, repository);
    await _addTv(tester, '8.8.8.8');
    expect(find.text(_l10n.failureNotLocalAddress), findsOneWidget);
    expect(repository.devices, isEmpty);
  });

  testWidgets('a wrong key is refused and the right key shows the buttons', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()..devices.add(_lounge);
    await _pump(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    await _pair(tester, '0000');
    expect(find.text(_l10n.failureWrongSecret), findsOneWidget);
    await _pair(tester, '4321');
    expect(find.text(_l10n.keySelect), findsOneWidget);
    expect(find.text(_l10n.keyMute), findsNothing);
    await tester.tap(find.text(_l10n.keySelect));
    await tester.pumpAndSettle();
    expect(repository.pressed, [('lounge', RemoteKey.select)]);
  });

  testWidgets('a failed press is shown without leaving the remote', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()
      ..devices.add(_lounge)
      ..paired.add('lounge');
    await _pump(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    repository.failure = const DeviceKnownFailure(
      DeviceFailureKind.controlDisabled,
    );
    await tester.tap(find.text(_l10n.keyVolumeUp));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.failureControlDisabled), findsOneWidget);
    expect(find.text(_l10n.keySelect), findsOneWidget);
  });

  testWidgets('an unreachable TV says so and retry reconnects', (tester) async {
    final repository = MemoryDevicesRepository()
      ..devices.add(_lounge)
      ..connection = const ConnectionUnreachable();
    await _pump(tester, repository);
    await tester.tap(find.text('Lounge'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.remoteUnreachableTitle), findsOneWidget);
    repository.connection = null;
    await tester.tap(find.text(_l10n.remoteRetry));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.remotePairTitle), findsOneWidget);
  });

  testWidgets('a locked store is explained on the list', (tester) async {
    final repository = MemoryDevicesRepository()
      ..failure = const DeviceKnownFailure(DeviceFailureKind.locked);
    await _pump(tester, repository);
    expect(find.text(_l10n.failureLocked), findsOneWidget);
  });

  testWidgets('removing a TV asks first and then drops it from the list', (
    tester,
  ) async {
    final repository = MemoryDevicesRepository()..devices.add(_lounge);
    await _pump(tester, repository);
    await tester.tap(find.text(_l10n.devicesRemove));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.devicesRemoveConfirm('Lounge')), findsOneWidget);
    await tester.tap(find.text(_l10n.devicesRemove).last);
    await tester.pumpAndSettle();
    expect(repository.devices, isEmpty);
    expect(find.text(_l10n.devicesEmptyTitle), findsOneWidget);
  });
}
