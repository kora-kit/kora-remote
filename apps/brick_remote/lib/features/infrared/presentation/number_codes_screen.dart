import 'package:brick_remote/features/devices/presentation/remote_key_text.dart';
import 'package:brick_remote/features/infrared/presentation/infrared_setup_controller.dart';
import 'package:brick_remote/features/infrared/presentation/number_code_form.dart';
import 'package:brick_remote/features/infrared/presentation/number_code_text.dart';
import 'package:brick_remote/features/infrared/presentation/number_codes_controller.dart';
import 'package:brick_remote/features/infrared/presentation/number_codes_save_form.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class NumberCodesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final state = ref.watch(numberCodesControllerProvider);
    final controller = ref.read(numberCodesControllerProvider.notifier);
    final problem = l10n.numberCodesProblem(state);
    return BrickScaffold(
      title: l10n.irCodesTitle,
      body: ListView(
        children: [
          if (problem != null) ...[
            BrickStatusBanner(message: problem, tone: BrickTone.warning),
            SizedBox(height: spacing.md),
          ],
          BrickListItem(
            title: l10n.irCodesIntroTitle,
            subtitle: l10n.irCodesIntro,
          ),
          NumberCodeForm(busy: state.busy, onAdd: controller.add),
          SizedBox(height: spacing.md),
          if (state.entries.isEmpty)
            BrickListItem(title: l10n.irCodesEmpty)
          else
            for (final entry in state.entries)
              BrickListItem(
                title: l10n.remoteKey(entry.key),
                subtitle: l10n.enteredCodeStatus(entry),
                icon: entry.unsendable == null ? Icons.sensors : Icons.block,
                trailing: BrickButton(
                  label: l10n.irCodeRemove,
                  variant: BrickButtonVariant.quiet,
                  onPressed: () => controller.remove(entry.key),
                ),
              ),
          SizedBox(height: spacing.lg),
          NumberCodesSaveForm(
            enabled: state.entries.isNotEmpty,
            busy: state.busy,
            onSave: (name, source, licence) async {
              final codeSet = await controller.save(
                name: name.trim().isEmpty ? l10n.irCodesDefaultName : name,
                source: source,
                licence: licence,
              );
              if (codeSet == null || !context.mounted) return;
              ref.read(infraredSetupControllerProvider.notifier).use(codeSet);
              context.pop();
            },
          ),
        ],
      ),
    );
  }
}
