import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class PrivacyScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KoraScaffold(
      title: l10n.privacyTitle,
      body: ListView(
        children: [
          KoraStatusBanner(
            message: l10n.privacySummary,
            tone: KoraTone.success,
          ),
          KoraListItem(
            title: l10n.privacyNetworkTitle,
            subtitle: l10n.privacyNetworkBody,
            icon: Icons.wifi,
          ),
          KoraListItem(
            title: l10n.privacyStorageTitle,
            subtitle: l10n.privacyStorageBody,
            icon: Icons.lock_outline,
          ),
          KoraListItem(
            title: l10n.privacyExportTitle,
            subtitle: l10n.privacyExportBody,
            icon: Icons.upload_file,
          ),
          KoraListItem(
            title: l10n.privacyTrackingTitle,
            subtitle: l10n.privacyTrackingBody,
            icon: Icons.visibility_off_outlined,
          ),
          KoraListItem(
            title: l10n.privacyPermissionsTitle,
            subtitle: l10n.privacyPermissionsBody,
            icon: Icons.verified_user_outlined,
          ),
        ],
      ),
    );
  }
}
