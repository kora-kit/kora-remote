import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/devices/presentation/add_device_sheet.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/devices_controller.dart';
import 'package:brick_remote/features/devices/presentation/discovery_sheet.dart';
import 'package:brick_remote/features/devices/presentation/load_state.dart';
import 'package:brick_remote/features/infrared/data/infrared_providers.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DevicesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final devices = ref.watch(devicesControllerProvider);
    return BrickScaffold(
      title: l10n.devicesTitle,
      actions: [
        BrickButton(
          label: l10n.devicesAdd,
          icon: Icons.add,
          variant: BrickButtonVariant.quiet,
          onPressed: () => AddDeviceSheet.show(context),
        ),
        if (ref.watch(hasInfraredEmitterProvider).value ?? false)
          BrickButton(
            label: l10n.devicesAddInfrared,
            icon: Icons.settings_remote_outlined,
            variant: BrickButtonVariant.quiet,
            onPressed: () => context.push(AppRoutes.infraredSetup),
          ),
      ],
      primaryAction: BrickButton(
        label: l10n.devicesFind,
        icon: Icons.search,
        expand: true,
        onPressed: () => DiscoverySheet.show(context),
      ),
      body: BrickAsyncView<List<SavedDevice>>(
        state: loadState(devices),
        isEmpty: (devices) => devices.isEmpty,
        data: (_, devices) => _DeviceList(devices: devices),
        empty: (_) => BrickEmptyState(
          icon: Icons.settings_remote_outlined,
          title: l10n.devicesEmptyTitle,
          message: l10n.devicesEmptyMessage,
        ),
        error: (_, failure) => BrickEmptyState(
          icon: Icons.error_outline,
          title: l10n.deviceFailure(failure),
          action: BrickButton(
            label: l10n.devicesRetry,
            variant: BrickButtonVariant.secondary,
            onPressed: () =>
                ref.read(devicesControllerProvider.notifier).reload(),
          ),
        ),
      ),
    );
  }
}

class _DeviceList extends ConsumerWidget {
  const new({required this.devices});

  final List<SavedDevice> devices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      children: [
        for (final device in devices)
          BrickListItem(
            title: device.name,
            subtitle: device.address ?? l10n.devicesInfrared,
            icon: Icons.tv,
            onTap: () => context.push(AppRoutes.remote(device.id)),
            trailing: BrickButton(
              label: l10n.devicesRemove,
              variant: BrickButtonVariant.quiet,
              onPressed: () => _remove(context, ref, device),
            ),
          ),
      ],
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    SavedDevice device,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await BrickConfirmSheet.show(
      context: context,
      title: l10n.devicesRemove,
      message: l10n.devicesRemoveConfirm(device.name),
      confirmLabel: l10n.devicesRemove,
      cancelLabel: l10n.devicesCancel,
    );
    if (confirmed) {
      await ref.read(devicesControllerProvider.notifier).remove(device.id);
    }
  }
}
