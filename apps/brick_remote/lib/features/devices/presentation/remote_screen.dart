import 'package:brick_remote/app/accent.dart';
import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/devices/presentation/debugging_help_sheet.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/devices_controller.dart';
import 'package:brick_remote/features/devices/presentation/load_state.dart';
import 'package:brick_remote/features/devices/presentation/pairing_form.dart';
import 'package:brick_remote/features/devices/presentation/remote_controller.dart';
import 'package:brick_remote/features/devices/presentation/remote_keypad.dart';
import 'package:brick_remote/features/devices/presentation/unavailable_view.dart';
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
      AsyncData(value: Ok(value: ConnectionReady(infrared: true))) => false,
      AsyncData(value: Ok(value: ConnectionNeedsPairing())) => false,
      AsyncData(value: Ok()) => true,
      _ => false,
    };
    return BrickDarkZone(
      accent: remoteAccent,
      child: BrickScaffold(
        title: _name(ref),
        immersive: true,
        actions: [
          if (connection case AsyncData(value: Ok(value: ConnectionReady())))
            Center(
              child: BrickStatusChip(
                label: l10n.remoteConnected,
                tone: BrickTone.success,
              ),
            ),
          if (_device(ref)?.bridge ?? false)
            BrickButton(
              label: l10n.remoteDebuggingHelp,
              variant: BrickButtonVariant.quiet,
              onPressed: () => DebuggingHelpSheet.show(context),
            ),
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
            ConnectionNeedsPairing(:final onDevice) => PairingForm(
              deviceId: deviceId,
              onDevice: onDevice,
            ),
            ConnectionControlDisabled() => UnavailableView(
              deviceId: deviceId,
              icon: Icons.block,
              title: l10n.remoteControlDisabledTitle,
              message: l10n.remoteControlDisabledMessage,
            ),
            ConnectionDebuggingOff() => UnavailableView(
              deviceId: deviceId,
              icon: Icons.developer_mode_outlined,
              title: l10n.remoteDebuggingOffTitle,
              message: l10n.remoteDebuggingOffMessage,
            ),
            ConnectionAsleep(:final canWake) => UnavailableView(
              deviceId: deviceId,
              icon: Icons.bedtime_outlined,
              title: l10n.remoteAsleepTitle,
              message: l10n.remoteAsleepMessage,
              canWake: canWake,
            ),
            ConnectionUnreachable(:final canWake) => UnavailableView(
              deviceId: deviceId,
              icon: Icons.wifi_off,
              title: l10n.remoteUnreachableTitle,
              message: l10n.remoteUnreachableMessage,
              canWake: canWake,
            ),
          },
          empty: (_) => const SizedBox.shrink(),
          error: (_, failure) => UnavailableView(
            deviceId: deviceId,
            icon: Icons.error_outline,
            title: l10n.deviceFailure(failure),
          ),
        ),
      ),
    );
  }

  String? _name(WidgetRef ref) => _device(ref)?.name;

  SavedDevice? _device(WidgetRef ref) {
    final devices = ref.watch(devicesControllerProvider);
    if (devices case AsyncData(value: Ok(:final value))) {
      for (final device in value) {
        if (device.id == deviceId) return device;
      }
    }
    return null;
  }
}
