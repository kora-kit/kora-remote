import 'package:brick_remote/features/devices/presentation/bridge_details_form.dart';
import 'package:brick_remote/features/devices/presentation/bridge_risk_view.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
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
    return BrickScaffold(
      title: AppLocalizations.of(context).bridgeSetupTitle,
      body: _confirmed
          ? const BridgeDetailsForm()
          : BridgeRiskView(
              onConfirmed: () => setState(() => _confirmed = true),
            ),
    );
  }
}
