import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/compatibility/domain/compatibility.dart';
import 'package:brick_remote/features/compatibility/presentation/compat_text.dart';
import 'package:brick_remote/features/compatibility/presentation/compatibility_controller.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CompatibilityAnswer extends ConsumerWidget {
  const new({required this.family, this.onChooseAnother, super.key});

  final String family;
  final VoidCallback? onChooseAnother;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final answer = ref.watch(compatAnswerProvider(family));
    final back = onChooseAnother;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (answer) {
          AsyncData(value: Ok(:final value)) => _Answer(answer: value),
          AsyncData(value: Err(:final failure)) => BrickEmptyState(
            title: l10n.deviceFailure(failure),
          ),
          AsyncError() => BrickEmptyState(title: l10n.failureUnexpected('app')),
          AsyncLoading() => BrickProgress(label: l10n.compatLoading),
        },
        if (back != null)
          BrickButton(
            label: l10n.compatChooseAnother,
            variant: BrickButtonVariant.quiet,
            onPressed: back,
          ),
      ],
    );
  }
}

class _Answer extends StatelessWidget {
  const new({required this.answer});

  final Compatibility answer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(
          message: l10n.compatRoute(answer.route),
          tone: answer.route == CompatRoute.none
              ? BrickTone.warning
              : BrickTone.success,
        ),
        _Section(
          title: l10n.compatWorks,
          icon: Icons.check,
          lines: [for (final f in answer.features) l10n.compatFeature(f)],
        ),
        _Section(
          title: l10n.compatBefore,
          icon: Icons.settings_outlined,
          lines: [for (final s in answer.steps) l10n.compatStep(s)],
        ),
        _Section(
          title: l10n.compatWontWork,
          icon: Icons.block,
          lines: [for (final g in answer.gaps) l10n.compatGap(g)],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const new({required this.title, required this.icon, required this.lines});

  final String title;
  final IconData icon;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) return const SizedBox.shrink();
    final tokens = context.brick;
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: tokens.typography.label.copyWith(
                color: tokens.colors.onSurface,
              ),
            ),
          ),
          for (final line in lines) BrickListItem(title: line, icon: icon),
        ],
      ),
    );
  }
}
