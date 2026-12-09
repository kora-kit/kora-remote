import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class BridgeRiskView extends StatelessWidget {
  const new({required this.onConfirmed, super.key});

  final VoidCallback onConfirmed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    return ListView(
      children: [
        Text(l10n.bridgeRiskTitle, style: tokens.typography.title),
        SizedBox(height: tokens.spacing.md),
        for (final point in [
          l10n.bridgeRiskDeveloper,
          l10n.bridgeRiskTurnOn,
          l10n.bridgeRiskOthers,
          l10n.bridgeRiskPrompt,
        ]) ...[
          Text(point, style: tokens.typography.body),
          SizedBox(height: tokens.spacing.sm),
        ],
        SizedBox(height: tokens.spacing.sm),
        BrickStatusBanner(message: l10n.bridgeTurnOff),
        SizedBox(height: tokens.spacing.lg),
        BrickButton(
          label: l10n.bridgeRiskConfirm,
          expand: true,
          onPressed: onConfirmed,
        ),
      ],
    );
  }
}
