import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/listed_controller.dart';
import 'package:brick_remote/features/devices/presentation/listed_sheet.dart';
import 'package:brick_remote/features/devices/presentation/text_sheet.dart';
import 'package:brick_remote/features/sleep/presentation/sleep_sheet.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class RemoteExtras extends StatelessWidget {
  const new({required this.deviceId, required this.connection, super.key});

  final String deviceId;
  final ConnectionReady connection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.md),
      child: Wrap(
        spacing: spacing.xs,
        runSpacing: spacing.xs,
        alignment: WrapAlignment.center,
        children: [
          BrickButton(
            label: l10n.layoutEdit,
            icon: Icons.dashboard_customize_outlined,
            variant: BrickButtonVariant.quiet,
            onPressed: () => context.push(AppRoutes.layout(deviceId)),
          ),
          if (!connection.infrared &&
              connection.keys.contains(RemoteKey.powerOff))
            BrickButton(
              label: l10n.sleepOpen,
              icon: Icons.bedtime_outlined,
              variant: BrickButtonVariant.quiet,
              onPressed: () => SleepSheet.show(context, deviceId),
            ),
          if (connection.text)
            BrickButton(
              label: l10n.remoteText,
              icon: Icons.keyboard_outlined,
              variant: BrickButtonVariant.quiet,
              onPressed: () => TextSheet.show(context, deviceId),
            ),
          if (connection.apps)
            BrickButton(
              label: l10n.remoteApps,
              icon: Icons.apps,
              variant: BrickButtonVariant.quiet,
              onPressed: () =>
                  ListedSheet.show(context, deviceId, ListedKind.apps),
            ),
          if (connection.inputs)
            BrickButton(
              label: l10n.remoteInputs,
              icon: Icons.input,
              variant: BrickButtonVariant.quiet,
              onPressed: () =>
                  ListedSheet.show(context, deviceId, ListedKind.inputs),
            ),
        ],
      ),
    );
  }
}
