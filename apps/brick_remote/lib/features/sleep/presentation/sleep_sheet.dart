import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/sleep/domain/sleep_timer.dart';
import 'package:brick_remote/features/sleep/presentation/sleep_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SleepSheet extends ConsumerStatefulWidget {
  const new({required this.deviceId, super.key});

  final String deviceId;

  static Future<void> show(BuildContext context, String deviceId) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).sleepTitle,
        builder: (_) => SleepSheet(deviceId: deviceId),
      );

  @override
  ConsumerState<SleepSheet> createState() => _SleepSheetState();
}

class _SleepSheetState extends ConsumerState<SleepSheet> {
  final _custom = TextEditingController();
  DeviceFailure? _failure;
  bool _invalid = false;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  Future<void> _start(int minutes) async {
    final failure = await ref
        .read(sleepControllerProvider(widget.deviceId).notifier)
        .start(minutes);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
    } else {
      setState(() => _failure = failure);
    }
  }

  Future<void> _startCustom() async {
    final minutes = int.tryParse(_custom.text.trim());
    if (minutes == null ||
        minutes < minSleepMinutes ||
        minutes > maxSleepMinutes) {
      setState(() => _invalid = true);
      return;
    }
    setState(() => _invalid = false);
    await _start(minutes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(message: l10n.sleepKeepOpen),
        if (failure != null)
          BrickStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: BrickTone.warning,
          ),
        for (final minutes in sleepPresets)
          BrickListItem(
            title: l10n.sleepMinutes(minutes),
            icon: Icons.bedtime_outlined,
            onTap: () => _start(minutes),
          ),
        SizedBox(height: spacing.sm),
        BrickInput(
          label: l10n.sleepCustomLabel,
          hint: l10n.sleepCustomHint(minSleepMinutes, maxSleepMinutes),
          errorText: _invalid
              ? l10n.sleepCustomHint(minSleepMinutes, maxSleepMinutes)
              : null,
          controller: _custom,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _startCustom(),
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.sleepStartCustom,
          variant: BrickButtonVariant.secondary,
          onPressed: _startCustom,
        ),
      ],
    );
  }
}
