import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class DebuggingHelpSheet extends StatelessWidget {
  const new({super.key});

  static Future<void> show(BuildContext context) => BrickBottomSheet.show<void>(
    context: context,
    title: AppLocalizations.of(context).bridgeTurnOffTitle,
    builder: (_) => const DebuggingHelpSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Text(
      AppLocalizations.of(context).bridgeTurnOff,
      style: tokens.typography.body,
    );
  }
}
