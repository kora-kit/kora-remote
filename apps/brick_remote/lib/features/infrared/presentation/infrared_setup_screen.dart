import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/infrared/presentation/code_finder_views.dart';
import 'package:brick_remote/features/infrared/presentation/code_set_review.dart';
import 'package:brick_remote/features/infrared/presentation/infrared_setup_controller.dart';
import 'package:brick_remote/features/infrared/presentation/setup_problem_text.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class InfraredSetupScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(infraredSetupControllerProvider);
    return BrickScaffold(
      title: l10n.irSetupTitle,
      body: switch (state) {
        InfraredSetupState(codeSet: final set?) => CodeSetReview(
          codeSet: set,
          state: state,
        ),
        InfraredSetupState(choosingKind: true) => KindChoice(state: state),
        InfraredSetupState(noMatch: true) => const NoMatchView(),
        _ => _ChooseFile(state: state),
      },
    );
  }
}

class _ChooseFile extends ConsumerWidget {
  const new({required this.state});

  final InfraredSetupState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final problem = l10n.setupProblem(state);
    return ListView(
      children: [
        if (problem != null) ...[
          BrickStatusBanner(message: problem, tone: BrickTone.warning),
          SizedBox(height: spacing.md),
        ],
        BrickEmptyState(
          icon: Icons.settings_remote_outlined,
          title: l10n.irChooseTitle,
          message: l10n.irChooseMessage,
          action: BrickButton(
            label: l10n.irChooseFile,
            icon: Icons.file_open_outlined,
            loading: state.busy,
            onPressed: state.busy
                ? null
                : ref.read(infraredSetupControllerProvider.notifier).choose,
          ),
        ),
        SizedBox(height: spacing.md),
        BrickButton(
          label: l10n.irEnterCodes,
          icon: Icons.dialpad,
          variant: BrickButtonVariant.secondary,
          expand: true,
          onPressed: state.busy
              ? null
              : () => context.push(AppRoutes.numberCodes),
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.irFindCodes,
          icon: Icons.manage_search,
          variant: BrickButtonVariant.secondary,
          expand: true,
          onPressed: state.busy
              ? null
              : ref.read(infraredSetupControllerProvider.notifier).findCodes,
        ),
      ],
    );
  }
}
