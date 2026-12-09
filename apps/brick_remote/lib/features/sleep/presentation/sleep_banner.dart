import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/sleep/domain/sleep_timer.dart';
import 'package:brick_remote/features/sleep/presentation/sleep_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final ended = BrickButton(
      label: l10n.sleepDismiss,
      variant: BrickButtonVariant.quiet,
      onPressed: controller.dismiss,
    );
    return switch (state) {
      SleepIdle() => const SizedBox.shrink(),
      SleepRunning(:final endsAt) => BrickStatusBanner(
        message: l10n.sleepRunning(
          MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(endsAt.toLocal())),
        ),
        icon: Icons.bedtime_outlined,
        action: BrickButton(
          label: l10n.sleepCancel,
          variant: BrickButtonVariant.quiet,
          onPressed: controller.cancel,
        ),
      ),
      SleepSent() => BrickStatusBanner(
        message: l10n.sleepSent,
        tone: BrickTone.success,
        action: ended,
      ),
      SleepAlreadyOff() => BrickStatusBanner(
        message: l10n.sleepAlreadyOff,
        action: ended,
      ),
      SleepAppClosed() => BrickStatusBanner(
        message: l10n.sleepAppClosed,
        tone: BrickTone.warning,
        action: ended,
      ),
      SleepFailed(:final failure) => BrickStatusBanner(
        message: l10n.sleepFailed(l10n.deviceFailure(failure)),
        tone: BrickTone.warning,
        action: ended,
      ),
    };
  }
}
