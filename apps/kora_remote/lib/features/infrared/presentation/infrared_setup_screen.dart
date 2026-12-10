import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_remote/app/router.dart';
import 'package:kora_remote/features/infrared/presentation/code_finder_views.dart';
import 'package:kora_remote/features/infrared/presentation/code_set_review.dart';
import 'package:kora_remote/features/infrared/presentation/infrared_setup_controller.dart';
import 'package:kora_remote/features/infrared/presentation/setup_problem_text.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class InfraredSetupScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(infraredSetupControllerProvider);
    return KoraScaffold(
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
    final spacing = context.kora.spacing;
    final problem = l10n.setupProblem(state);
    return ListView(
      children: [
        if (problem != null) ...[
          KoraStatusBanner(message: problem, tone: KoraTone.warning),
          SizedBox(height: spacing.md),
        ],
        KoraEmptyState(
          icon: Icons.settings_remote_outlined,
          title: l10n.irChooseTitle,
          message: l10n.irChooseMessage,
          action: KoraButton(
            label: l10n.irChooseFile,
            icon: Icons.file_open_outlined,
            loading: state.busy,
            onPressed: state.busy
                ? null
                : ref.read(infraredSetupControllerProvider.notifier).choose,
          ),
        ),
        SizedBox(height: spacing.md),
        KoraButton(
          label: l10n.irEnterCodes,
          icon: Icons.dialpad,
          variant: KoraButtonVariant.secondary,
          expand: true,
          onPressed: state.busy
              ? null
              : () => context.push(AppRoutes.numberCodes),
        ),
        SizedBox(height: spacing.sm),
        KoraButton(
          label: l10n.irFindCodes,
          icon: Icons.manage_search,
          variant: KoraButtonVariant.secondary,
          expand: true,
          onPressed: state.busy
              ? null
              : ref.read(infraredSetupControllerProvider.notifier).findCodes,
        ),
      ],
    );
  }
}
