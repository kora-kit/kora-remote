import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/remote_key_text.dart';
import 'package:brick_remote/features/infrared/presentation/infrared_setup_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class TestPressBanner extends ConsumerWidget {
  const new({required this.tested, this.answer, super.key});

  final RemoteKey tested;
  final TestAnswer? answer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final controller = ref.read(infraredSetupControllerProvider.notifier);
    final message = switch (answer) {
      null => l10n.irTestSent(l10n.remoteKey(tested)),
      TestAnswer.responded => l10n.irTestResponded,
      TestAnswer.nothing => l10n.irTestNothing,
    };
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.md),
      child: BrickStatusBanner(
        message: message,
        tone: answer == TestAnswer.nothing
            ? BrickTone.warning
            : BrickTone.neutral,
        action: switch (answer) {
          null => Wrap(
            spacing: spacing.sm,
            children: [
              BrickButton(
                label: l10n.irTestYes,
                variant: BrickButtonVariant.secondary,
                onPressed: () => controller.answer(TestAnswer.responded),
              ),
              BrickButton(
                label: l10n.irTestNo,
                variant: BrickButtonVariant.quiet,
                onPressed: () => controller.answer(TestAnswer.nothing),
              ),
            ],
          ),
          TestAnswer.nothing => BrickButton(
            label: l10n.irChooseAnother,
            variant: BrickButtonVariant.quiet,
            onPressed: controller.chooseAnother,
          ),
          TestAnswer.responded => null,
        },
      ),
    );
  }
}
