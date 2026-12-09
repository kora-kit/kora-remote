import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class NumberCodesSaveForm extends StatefulWidget {
  const new({
    required this.enabled,
    required this.busy,
    required this.onSave,
    super.key,
  });

  final bool enabled;
  final bool busy;
  final Future<void> Function(String name, String source, String licence)
  onSave;

  @override
  State<NumberCodesSaveForm> createState() => _NumberCodesSaveFormState();
}

class _NumberCodesSaveFormState extends State<NumberCodesSaveForm> {
  final _name = TextEditingController();
  final _source = TextEditingController();
  final _licence = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _source.dispose();
    _licence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final ready = widget.enabled && !widget.busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(label: l10n.irCodesName, controller: _name),
        SizedBox(height: spacing.sm),
        BrickInput(
          label: l10n.irCodesSource,
          hint: l10n.irCodesSourceHint,
          controller: _source,
        ),
        SizedBox(height: spacing.sm),
        BrickInput(label: l10n.irCodesLicence, controller: _licence),
        SizedBox(height: spacing.md),
        BrickButton(
          label: l10n.irCodesSave,
          expand: true,
          loading: widget.busy,
          onPressed: ready
              ? () => widget.onSave(_name.text, _source.text, _licence.text)
              : null,
        ),
      ],
    );
  }
}
