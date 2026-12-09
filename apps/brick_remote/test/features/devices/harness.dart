import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_remote/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final l10n = AppLocalizationsEn();

const lounge = SavedDevice(
  id: 'lounge',
  name: 'Lounge',
  address: '192.168.1.20',
);

Future<void> pumpApp(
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
