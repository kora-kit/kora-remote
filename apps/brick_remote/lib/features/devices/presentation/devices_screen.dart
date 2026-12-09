import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/compatibility/presentation/compatibility_sheet.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/devices/presentation/add_choice_sheet.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/devices_controller.dart';
import 'package:brick_remote/features/devices/presentation/discovery_sheet.dart';
import 'package:brick_remote/features/devices/presentation/load_state.dart';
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
      largeTitle: true,
      actions: [
        BrickButton(
          label: l10n.devicesAddMenu,
          icon: Icons.add,
          variant: BrickButtonVariant.quiet,
          onPressed: () => AddChoiceSheet.show(context),
        ),
        BrickButton(
          label: l10n.settingsOpen,
          icon: Icons.settings_outlined,
          variant: BrickButtonVariant.quiet,
          onPressed: () => context.push(AppRoutes.settings),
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
          action: BrickButton(
            label: l10n.compatOpen,
            variant: BrickButtonVariant.secondary,
            onPressed: () => CompatibilitySheet.show(context),
          ),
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

const _hues = <BrickHue>[
  BrickHue.violet,
  BrickHue.lagoon,
  BrickHue.ember,
  BrickHue.cobalt,
  BrickHue.rose,
];

class _DeviceList extends ConsumerWidget {
  const new({required this.devices});

  final List<SavedDevice> devices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return ListView(
      padding: EdgeInsets.symmetric(vertical: spacing.sm),
      children: [
        for (final (index, device) in devices.indexed) ...[
          BrickCardItem(
            title: device.name,
            subtitle: device.address ?? l10n.devicesInfrared,
            icon: device.address == null
                ? Icons.settings_remote_rounded
                : Icons.tv_rounded,
            hue: _hues[index % _hues.length],
            onTap: () => context.push(AppRoutes.remote(device.id)),
            trailing: BrickButton(
              label: l10n.devicesRemove,
              variant: BrickButtonVariant.quiet,
              onPressed: () => _remove(context, ref, device),
            ),
          ),
          SizedBox(height: spacing.sm),
        ],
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
