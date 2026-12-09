import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/remote_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class UnavailableView extends ConsumerStatefulWidget {
  const new({
    required this.deviceId,
    required this.icon,
    required this.title,
    this.message,
    this.canWake = false,
    super.key,
  });

  final String deviceId;
  final IconData icon;
  final String title;
  final String? message;
  final bool canWake;

  @override
  ConsumerState<UnavailableView> createState() => _UnavailableViewState();
}

class _UnavailableViewState extends ConsumerState<UnavailableView> {
  String? _notice;
  bool _waking = false;

  RemoteController get _remote =>
      ref.read(remoteControllerProvider(widget.deviceId).notifier);

  Future<void> _wake() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _waking = true;
      _notice = null;
    });
    final result = await _remote.wake();
    if (!mounted) return;
    setState(() {
      _waking = false;
      _notice = switch (result) {
        Ok(value: WakeOutcome.ready) => null,
        Ok(value: WakeOutcome.gaveUp) => l10n.remoteWakeGaveUp,
        Err(:final failure) => l10n.deviceFailure(failure),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return BrickEmptyState(
      icon: widget.icon,
      title: widget.title,
      message: _notice ?? widget.message,
      action: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.canWake) ...[
            BrickButton(
              label: _waking ? l10n.remoteWaking : l10n.remoteWake,
              icon: Icons.power_settings_new,
              loading: _waking,
              onPressed: _waking ? null : _wake,
            ),
            SizedBox(height: spacing.sm),
          ],
          BrickButton(
            label: l10n.remoteRetry,
            variant: BrickButtonVariant.secondary,
            onPressed: _waking ? null : _remote.reconnect,
          ),
        ],
      ),
    );
  }
}
