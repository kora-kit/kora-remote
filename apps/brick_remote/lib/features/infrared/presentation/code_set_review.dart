import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/remote_key_text.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/presentation/code_finder_views.dart';
import 'package:brick_remote/features/infrared/presentation/infrared_setup_controller.dart';
import 'package:brick_remote/features/infrared/presentation/save_device_form.dart';
import 'package:brick_remote/features/infrared/presentation/test_press_banner.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CodeSetReview extends ConsumerWidget {
  const new({required this.codeSet, required this.state, super.key});

  final CodeSet codeSet;
  final InfraredSetupState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final controller = ref.read(infraredSetupControllerProvider.notifier);
    final failure = state.failure;
    return ListView(
      children: [
        BrickStatusBanner(
          message: l10n.irSendableCount(
            codeSet.sendable.length,
            codeSet.codes.length,
          ),
          tone: BrickTone.success,
        ),
        if (state.alreadyPresent) ...[
          SizedBox(height: spacing.sm),
          BrickStatusBanner(message: l10n.irAlreadyPresent),
        ],
        if (failure != null) ...[
          SizedBox(height: spacing.sm),
          BrickStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: BrickTone.warning,
          ),
        ],
        SizedBox(height: spacing.md),
        if (state.candidates.isNotEmpty) CandidateBanner(state: state),
        if (state.tested case final tested?)
          TestPressBanner(
            tested: tested,
            answer: state.answer,
            finding: state.candidates.isNotEmpty,
          ),
        BrickListItem(title: l10n.irTestTitle, subtitle: l10n.irTestMessage),
        for (final code in codeSet.sendable)
          BrickListItem(
            title: l10n.remoteKey(code.key),
            icon: Icons.sensors,
            onTap: state.busy ? null : () => controller.test(code.key),
          ),
        for (final code in codeSet.codes)
          if (code.unsendable case final reason?)
            BrickListItem(
              title: l10n.remoteKey(code.key),
              subtitle: l10n.deviceFailureKind(reason),
              icon: Icons.block,
            ),
        SizedBox(height: spacing.md),
        SaveDeviceForm(
          suggestedName: codeSet.name,
          busy: state.busy,
          onSave: (name) async {
            final result = await controller.save(name);
            if (result case Ok(:final value) when context.mounted) {
              context.pushReplacement(AppRoutes.remote(value.id));
            }
          },
        ),
      ],
    );
  }
}
