import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class PrivacyScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickScaffold(
      title: l10n.privacyTitle,
      body: ListView(
        children: [
          BrickStatusBanner(
            message: l10n.privacySummary,
            tone: BrickTone.success,
          ),
          BrickListItem(
            title: l10n.privacyNetworkTitle,
            subtitle: l10n.privacyNetworkBody,
            icon: Icons.wifi,
          ),
          BrickListItem(
            title: l10n.privacyStorageTitle,
            subtitle: l10n.privacyStorageBody,
            icon: Icons.lock_outline,
          ),
          BrickListItem(
            title: l10n.privacyExportTitle,
            subtitle: l10n.privacyExportBody,
            icon: Icons.upload_file,
          ),
          BrickListItem(
            title: l10n.privacyTrackingTitle,
            subtitle: l10n.privacyTrackingBody,
            icon: Icons.visibility_off_outlined,
          ),
          BrickListItem(
            title: l10n.privacyPermissionsTitle,
            subtitle: l10n.privacyPermissionsBody,
            icon: Icons.verified_user_outlined,
          ),
        ],
      ),
    );
  }
}
