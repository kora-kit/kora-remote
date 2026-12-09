import 'package:brick_remote/app/clock_provider.dart';
import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/compatibility/data/compatibility_providers.dart';
import 'package:brick_remote/features/compatibility/data/memory_compatibility_repository.dart';
import 'package:brick_remote/features/controls/data/controls_providers.dart';
import 'package:brick_remote/features/controls/data/memory_control_surface.dart';
import 'package:brick_remote/features/data/data/data_providers.dart';
import 'package:brick_remote/features/data/data/memory_user_data_repository.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/data/memory_layout_repository.dart';
import 'package:brick_remote/features/devices/data/memory_local_network.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/infrared/data/infrared_providers.dart';
import 'package:brick_remote/features/infrared/data/memory_infrared_repository.dart';
import 'package:brick_remote/features/infrared/domain/code_file_source.dart';
import 'package:brick_remote/features/sleep/data/memory_screen_awake.dart';
import 'package:brick_remote/features/sleep/data/memory_sleep_timer_repository.dart';
import 'package:brick_remote/features/sleep/data/sleep_providers.dart';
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

final class Look {
  const new({this.dark = false, this.textScale = 1, this.rtl = false});

  final bool dark;
  final double textScale;
  final bool rtl;

  @override
  String toString() => [
    if (dark) 'dark',
    if (textScale != 1) 'text x$textScale',
    if (rtl) 'right to left',
  ].join(', ');
}

class FixedCodeFile implements CodeFileSource {
  new([this.picked = const PickCancelled()]);

  PickedCodeFile picked;

  @override
  Future<PickedCodeFile> pick() async => picked;
}

Future<void> pumpApp(
  WidgetTester tester,
  MemoryDevicesRepository repository, {
  MemoryInfraredRepository? infrared,
  CodeFileSource? files,
  MemoryLocalNetwork? network,
  MemoryLayoutRepository? layouts,
  MemoryCompatibilityRepository? compatibility,
  MemoryUserDataRepository? userData,
  MemoryDataFileStore? dataFiles,
  MemorySleepTimerRepository? sleep,
  MemoryScreenAwake? awake,
  MemoryControlSurface? controls,
  Look look = const Look(),
}) async {
  final timers = sleep ?? MemorySleepTimerRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        devicesRepositoryProvider.overrideWithValue(repository),
        infraredRepositoryProvider.overrideWithValue(
          infrared ?? (MemoryInfraredRepository(repository)..emitter = false),
        ),
        codeFileSourceProvider.overrideWithValue(files ?? FixedCodeFile()),
        localNetworkProvider.overrideWithValue(network ?? MemoryLocalNetwork()),
        sleepTimerRepositoryProvider.overrideWithValue(timers),
        screenAwakeProvider.overrideWithValue(awake ?? MemoryScreenAwake()),
        controlSurfaceProvider.overrideWithValue(
          controls ?? MemoryControlSurface(),
        ),
        clockProvider.overrideWithValue(() => timers.now),
        userDataRepositoryProvider.overrideWithValue(
          userData ?? MemoryUserDataRepository(),
        ),
        dataFileStoreProvider.overrideWithValue(
          dataFiles ?? MemoryDataFileStore(),
        ),
        compatibilityRepositoryProvider.overrideWithValue(
          compatibility ?? MemoryCompatibilityRepository(),
        ),
        layoutRepositoryProvider.overrideWithValue(
          layouts ?? MemoryLayoutRepository(),
        ),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: look.dark ? BrickTheme.dark() : BrickTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(look.textScale)),
            child: Directionality(
              textDirection: look.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: ref.watch(appRouterProvider),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
