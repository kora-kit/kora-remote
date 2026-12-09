import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class SaveDeviceForm extends StatefulWidget {
  const new({
    required this.suggestedName,
    required this.busy,
    required this.onSave,
    super.key,
  });

  final String suggestedName;
  final bool busy;
  final Future<void> Function(String name) onSave;

  @override
  State<SaveDeviceForm> createState() => _SaveDeviceFormState();
}

class _SaveDeviceFormState extends State<SaveDeviceForm> {
  late final _name = TextEditingController(text: widget.suggestedName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(
          label: l10n.addDeviceNameLabel,
          controller: _name,
          textInputAction: TextInputAction.done,
          onSubmitted: widget.busy ? null : widget.onSave,
        ),
        SizedBox(height: spacing.md),
        BrickButton(
          label: l10n.irSave,
          expand: true,
          loading: widget.busy,
          onPressed: widget.busy ? null : () => widget.onSave(_name.text),
        ),
      ],
    );
  }
}
