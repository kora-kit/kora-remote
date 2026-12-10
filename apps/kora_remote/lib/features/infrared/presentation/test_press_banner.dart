import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_remote/features/devices/domain/remote_key.dart';
import 'package:kora_remote/features/devices/presentation/remote_key_text.dart';
import 'package:kora_remote/features/infrared/presentation/infrared_setup_controller.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class TestPressBanner extends ConsumerWidget {
  const new({
    required this.tested,
    this.answer,
    this.finding = false,
    super.key,
  });

  final RemoteKey tested;
  final TestAnswer? answer;
  final bool finding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final controller = ref.read(infraredSetupControllerProvider.notifier);
    final message = switch (answer) {
      null => l10n.irTestSent(l10n.remoteKey(tested)),
      TestAnswer.responded => l10n.irTestResponded,
      TestAnswer.nothing =>
        finding ? l10n.irTestNothingSet : l10n.irTestNothing,
    };
    final buttons = switch (answer) {
      null => [
        KoraButton(
          label: l10n.irTestYes,
          variant: KoraButtonVariant.secondary,
          onPressed: () => controller.answer(TestAnswer.responded),
        ),
        KoraButton(
          label: l10n.irTestNo,
          variant: KoraButtonVariant.quiet,
          onPressed: () => controller.answer(TestAnswer.nothing),
        ),
      ],
      TestAnswer.nothing => [
        KoraButton(
          label: finding ? l10n.irNextSet : l10n.irChooseAnother,
          variant: KoraButtonVariant.quiet,
          onPressed: finding
              ? controller.nextCandidate
              : controller.chooseAnother,
        ),
      ],
      TestAnswer.responded => <Widget>[],
    };
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KoraStatusBanner(
            message: message,
            tone: answer == TestAnswer.nothing
                ? KoraTone.warning
                : KoraTone.neutral,
          ),
          if (buttons.isNotEmpty) ...[
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: buttons,
            ),
          ],
        ],
      ),
    );
  }
}
