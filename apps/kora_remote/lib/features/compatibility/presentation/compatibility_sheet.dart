import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_remote/app/result.dart';
import 'package:kora_remote/features/compatibility/domain/compatibility.dart';
import 'package:kora_remote/features/compatibility/presentation/compat_text.dart';
import 'package:kora_remote/features/compatibility/presentation/compatibility_answer.dart';
import 'package:kora_remote/features/compatibility/presentation/compatibility_controller.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class CompatibilitySheet extends StatefulWidget {
  const new({this.family, super.key});

  final String? family;

  static Future<void> show(BuildContext context, {String? family}) =>
      KoraBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).compatTitle,
        builder: (_) => CompatibilitySheet(family: family),
      );

  @override
  State<CompatibilitySheet> createState() => _CompatibilitySheetState();
}

class _CompatibilitySheetState extends State<CompatibilitySheet> {
  late String? _family = widget.family;

  @override
  Widget build(BuildContext context) {
    final family = _family;
    if (family == null) {
      return _Families(onChoose: (id) => setState(() => _family = id));
    }
    return CompatibilityAnswer(
      family: family,
      onChooseAnother: widget.family == null
          ? () => setState(() => _family = null)
          : null,
    );
  }
}

class _Families extends ConsumerWidget {
  const new({required this.onChoose});

  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final families = ref.watch(compatFamiliesProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KoraStatusBanner(message: l10n.compatIntro),
        switch (families) {
          AsyncData(value: Ok(:final value)) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final family in value)
                KoraListItem(
                  title: l10n.familyName(family.id),
                  subtitle: family.supported
                      ? l10n.compatSupported
                      : l10n.compatNotYet,
                  icon: family.supported
                      ? Icons.check_circle_outline
                      : Icons.schedule,
                  onTap: () => onChoose(family.id),
                ),
              KoraListItem(
                title: l10n.familyOther,
                icon: Icons.help_outline,
                onTap: () => onChoose(DeviceFamily.other),
              ),
            ],
          ),
          AsyncData(value: Err(:final failure)) => KoraEmptyState(
            title: l10n.deviceFailure(failure),
          ),
          AsyncError() => KoraEmptyState(title: l10n.failureUnexpected('app')),
          AsyncLoading() => KoraProgress(label: l10n.compatLoading),
        },
      ],
    );
  }
}
