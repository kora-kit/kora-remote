import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/remote_key_text.dart';
import 'package:brick_remote/features/infrared/presentation/key_choice_sheet.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class NumberCodeForm extends StatefulWidget {
  const new({required this.busy, required this.onAdd, super.key});

  final bool busy;
  final Future<bool> Function(RemoteKey key, String text) onAdd;

  @override
  State<NumberCodeForm> createState() => _NumberCodeFormState();
}

class _NumberCodeFormState extends State<NumberCodeForm> {
  final _text = TextEditingController();
  RemoteKey _key = RemoteKey.powerToggle;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final key = await KeyChoiceSheet.show(context);
    if (key != null && mounted) setState(() => _key = key);
  }

  Future<void> _add() async {
    if (_text.text.trim().isEmpty) return;
    if (await widget.onAdd(_key, _text.text) && mounted) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickListItem(
          title: l10n.irCodeKey(l10n.remoteKey(_key)),
          icon: Icons.keyboard_outlined,
          trailing: const Icon(Icons.expand_more),
          onTap: widget.busy ? null : _choose,
        ),
        SizedBox(height: spacing.sm),
        BrickInput(
          label: l10n.irCodeLabel,
          hint: l10n.irCodeHint,
          controller: _text,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.irCodeAdd,
          icon: Icons.add,
          expand: true,
          variant: BrickButtonVariant.secondary,
          loading: widget.busy,
          onPressed: widget.busy ? null : _add,
        ),
      ],
    );
  }
}
