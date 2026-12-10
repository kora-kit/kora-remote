import 'package:go_router/go_router.dart';
import 'package:kora_remote/app/router.dart';
import 'package:kora_remote/features/devices/domain/device_connection.dart';
import 'package:kora_remote/features/devices/domain/remote_key.dart';
import 'package:kora_remote/features/devices/presentation/listed_controller.dart';
import 'package:kora_remote/features/devices/presentation/listed_sheet.dart';
import 'package:kora_remote/features/devices/presentation/text_sheet.dart';
import 'package:kora_remote/features/sleep/presentation/sleep_sheet.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class RemoteExtras extends StatelessWidget {
  const new({required this.deviceId, required this.connection, super.key});

  final String deviceId;
  final ConnectionReady connection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.md),
      child: Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.sm,
        alignment: WrapAlignment.center,
        children: [
          KoraChip(
            label: l10n.layoutEdit,
            icon: Icons.dashboard_customize_outlined,
            onTap: () => context.push(AppRoutes.layout(deviceId)),
          ),
          if (connection.keys.contains(RemoteKey.powerOff))
            KoraChip(
              label: l10n.sleepOpen,
              icon: Icons.bedtime_outlined,
              onTap: () => SleepSheet.show(context, deviceId),
            ),
          if (connection.text)
            KoraChip(
              label: l10n.remoteText,
              icon: Icons.keyboard_outlined,
              onTap: () => TextSheet.show(context, deviceId),
            ),
          if (connection.apps)
            KoraChip(
              label: l10n.remoteApps,
              icon: Icons.apps,
              onTap: () => ListedSheet.show(context, deviceId, ListedKind.apps),
            ),
          if (connection.inputs)
            KoraChip(
              label: l10n.remoteInputs,
              icon: Icons.input,
              onTap: () =>
                  ListedSheet.show(context, deviceId, ListedKind.inputs),
            ),
        ],
      ),
    );
  }
}
