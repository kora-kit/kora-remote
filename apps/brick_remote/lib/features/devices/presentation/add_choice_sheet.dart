import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/compatibility/presentation/compatibility_sheet.dart';
import 'package:brick_remote/features/devices/presentation/add_device_sheet.dart';
import 'package:brick_remote/features/infrared/data/infrared_providers.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum AddChoice { address, bridge, infrared, compatibility }

class AddChoiceSheet extends ConsumerWidget {
  const new({super.key});

  static Future<void> show(BuildContext context) async {
    final choice = await BrickBottomSheet.show<AddChoice>(
      context: context,
      title: AppLocalizations.of(context).devicesAddMenu,
      builder: (_) => const AddChoiceSheet(),
    );
    if (!context.mounted) return;
    switch (choice) {
      case AddChoice.address:
        await AddDeviceSheet.show(context);
      case AddChoice.bridge:
        await context.push(AppRoutes.bridgeSetup);
      case AddChoice.infrared:
        await context.push(AppRoutes.infraredSetup);
      case AddChoice.compatibility:
        await CompatibilitySheet.show(context);
      case null:
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickListItem(
          title: l10n.devicesAdd,
          subtitle: l10n.devicesAddAddressHint,
          icon: Icons.lan_outlined,
          onTap: () => navigator.pop(AddChoice.address),
        ),
        BrickListItem(
          title: l10n.devicesAddBridge,
          subtitle: l10n.devicesAddBridgeHint,
          icon: Icons.cast_outlined,
          onTap: () => navigator.pop(AddChoice.bridge),
        ),
        if (ref.watch(hasInfraredEmitterProvider).value ?? false)
          BrickListItem(
            title: l10n.devicesAddInfrared,
            subtitle: l10n.devicesAddInfraredHint,
            icon: Icons.settings_remote_outlined,
            onTap: () => navigator.pop(AddChoice.infrared),
          ),
        BrickListItem(
          title: l10n.compatOpen,
          icon: Icons.fact_check_outlined,
          onTap: () => navigator.pop(AddChoice.compatibility),
        ),
      ],
    );
  }
}
