import 'package:kora_remote/features/devices/presentation/bridge_details_form.dart';
import 'package:kora_remote/features/devices/presentation/bridge_risk_view.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class BridgeSetupScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<BridgeSetupScreen> createState() => _BridgeSetupScreenState();
}

class _BridgeSetupScreenState extends State<BridgeSetupScreen> {
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    return KoraScaffold(
      title: AppLocalizations.of(context).bridgeSetupTitle,
      body: _confirmed
          ? const BridgeDetailsForm()
          : BridgeRiskView(
              onConfirmed: () => setState(() => _confirmed = true),
            ),
    );
  }
}
