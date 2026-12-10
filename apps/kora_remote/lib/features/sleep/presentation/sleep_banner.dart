import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/features/sleep/domain/sleep_timer.dart';
import 'package:kora_remote/features/sleep/presentation/sleep_controller.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class SleepBanner extends ConsumerStatefulWidget {
  const new({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<SleepBanner> createState() => _SleepBannerState();
}

class _SleepBannerState extends ConsumerState<SleepBanner> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () =>
          ref.read(sleepControllerProvider(widget.deviceId).notifier).leave(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deviceId = widget.deviceId;
    final l10n = AppLocalizations.of(context);
    final provider = sleepControllerProvider(deviceId);
    final controller = ref.read(provider.notifier);
    final state = ref.watch(provider).value ?? const SleepIdle();
    final ended = KoraButton(
      label: l10n.sleepDismiss,
      variant: KoraButtonVariant.quiet,
      onPressed: controller.dismiss,
    );
    return switch (state) {
      SleepIdle() => const SizedBox.shrink(),
      SleepRunning(:final endsAt) => KoraStatusBanner(
        message: l10n.sleepRunning(
          MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(endsAt.toLocal())),
        ),
        icon: Icons.bedtime_outlined,
        action: KoraButton(
          label: l10n.sleepCancel,
          variant: KoraButtonVariant.quiet,
          onPressed: controller.cancel,
        ),
      ),
      SleepSent() => KoraStatusBanner(
        message: l10n.sleepSent,
        tone: KoraTone.success,
        action: ended,
      ),
      SleepAlreadyOff() => KoraStatusBanner(
        message: l10n.sleepAlreadyOff,
        action: ended,
      ),
      SleepAppClosed() => KoraStatusBanner(
        message: l10n.sleepAppClosed,
        tone: KoraTone.warning,
        action: ended,
      ),
      SleepFailed(:final failure) => KoraStatusBanner(
        message: l10n.sleepFailed(l10n.deviceFailure(failure)),
        tone: KoraTone.warning,
        action: ended,
      ),
    };
  }
}
