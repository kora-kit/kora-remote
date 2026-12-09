import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/devices_controller.dart';
import 'package:brick_remote/features/devices/presentation/load_state.dart';
import 'package:brick_remote/features/devices/presentation/pairing_form.dart';
import 'package:brick_remote/features/devices/presentation/remote_controller.dart';
import 'package:brick_remote/features/devices/presentation/remote_keypad.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RemoteScreen extends ConsumerWidget {
  const new({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = remoteControllerProvider(deviceId);
    final connection = ref.watch(provider);
    final paired = switch (connection) {
      AsyncData(value: Ok(value: ConnectionNeedsPairing())) => false,
      AsyncData(value: Ok()) => true,
      _ => false,
    };
    return BrickScaffold(
      title: _name(ref),
      actions: [
        if (paired)
          BrickButton(
            label: l10n.remoteForget,
            variant: BrickButtonVariant.quiet,
            onPressed: () => ref.read(provider.notifier).forget(),
          ),
      ],
      body: BrickAsyncView<DeviceConnection>(
        state: loadState(connection),
        data: (_, connection) => switch (connection) {
          final ConnectionReady ready => RemoteKeypad(
            deviceId: deviceId,
            connection: ready,
          ),
          ConnectionNeedsPairing() => PairingForm(deviceId: deviceId),
          ConnectionControlDisabled() => _Unavailable(
            deviceId: deviceId,
            icon: Icons.block,
            title: l10n.remoteControlDisabledTitle,
            message: l10n.remoteControlDisabledMessage,
          ),
          ConnectionAsleep() => _Unavailable(
            deviceId: deviceId,
            icon: Icons.bedtime_outlined,
            title: l10n.remoteAsleepTitle,
            message: l10n.remoteAsleepMessage,
          ),
          ConnectionUnreachable() => _Unavailable(
            deviceId: deviceId,
            icon: Icons.wifi_off,
            title: l10n.remoteUnreachableTitle,
            message: l10n.remoteUnreachableMessage,
          ),
        },
        empty: (_) => const SizedBox.shrink(),
        error: (_, failure) => _Unavailable(
          deviceId: deviceId,
          icon: Icons.error_outline,
          title: l10n.deviceFailure(failure),
        ),
      ),
    );
  }

  String? _name(WidgetRef ref) {
    final devices = ref.watch(devicesControllerProvider);
    if (devices case AsyncData(value: Ok(:final value))) {
      for (final device in value) {
        if (device.id == deviceId) return device.name;
      }
    }
    return null;
  }
}

class _Unavailable extends ConsumerWidget {
  const new({
    required this.deviceId,
    required this.icon,
    required this.title,
    this.message,
  });

  final String deviceId;
  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BrickEmptyState(
      icon: icon,
      title: title,
      message: message,
      action: BrickButton(
        label: AppLocalizations.of(context).remoteRetry,
        variant: BrickButtonVariant.secondary,
        onPressed: () =>
            ref.read(remoteControllerProvider(deviceId).notifier).reconnect(),
      ),
    );
  }
}
