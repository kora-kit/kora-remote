import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_remote/app/router.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/features/devices/presentation/remote_key_text.dart';
import 'package:kora_remote/features/infrared/domain/code_set.dart';
import 'package:kora_remote/features/infrared/presentation/infrared_setup_controller.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class KindChoice extends ConsumerWidget {
  const new({required this.state, super.key});

  final InfraredSetupState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final controller = ref.read(infraredSetupControllerProvider.notifier);
    final failure = state.failure;
    return ListView(
      children: [
        KoraListItem(title: l10n.irFindTitle, subtitle: l10n.irFindMessage),
        if (failure != null) ...[
          KoraStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: KoraTone.warning,
          ),
          SizedBox(height: spacing.sm),
        ],
        for (final kind in DeviceKind.values)
          KoraListItem(
            title: l10n.deviceKind(kind),
            icon: Icons.chevron_right,
            onTap: state.busy ? null : () => controller.find(kind),
          ),
      ],
    );
  }
}

class NoMatchView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final controller = ref.read(infraredSetupControllerProvider.notifier);
    return ListView(
      children: [
        KoraEmptyState(
          icon: Icons.search_off,
          title: l10n.irNoMatchTitle,
          message: l10n.irNoMatchMessage,
          action: KoraButton(
            label: l10n.irChooseFile,
            icon: Icons.file_open_outlined,
            onPressed: controller.choose,
          ),
        ),
        SizedBox(height: spacing.md),
        KoraButton(
          label: l10n.irEnterCodes,
          icon: Icons.dialpad,
          variant: KoraButtonVariant.secondary,
          expand: true,
          onPressed: () => context.push(AppRoutes.numberCodes),
        ),
      ],
    );
  }
}

class CandidateBanner extends StatelessWidget {
  const new({required this.state, super.key});

  final InfraredSetupState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final candidate = state.candidates[state.candidate];
    return Padding(
      padding: EdgeInsets.only(bottom: context.kora.spacing.sm),
      child: KoraStatusBanner(
        message: [
          l10n.irCandidateOf(state.candidate + 1, state.candidates.length),
          if (!candidate.verified) l10n.irCandidateUnverified,
          l10n.irCandidateTry(l10n.remoteKey(candidate.testKey)),
        ].join(' '),
      ),
    );
  }
}

extension DeviceKindText on AppLocalizations {
  String deviceKind(DeviceKind kind) => switch (kind) {
    DeviceKind.tv => kindTv,
    DeviceKind.projector => kindProjector,
    DeviceKind.sound => kindSound,
    DeviceKind.setTop => kindSetTop,
    DeviceKind.mediaPlayer => kindMediaPlayer,
  };
}
