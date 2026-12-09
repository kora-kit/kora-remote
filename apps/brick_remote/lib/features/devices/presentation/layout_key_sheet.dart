import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/remote_key_text.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

enum LayoutKeyAction { earlier, later, hide }

class LayoutKeySheet extends StatelessWidget {
  const new({required this.first, required this.last, super.key});

  final bool first;
  final bool last;

  static Future<LayoutKeyAction?> show(
    BuildContext context,
    RemoteKey key, {
    required bool first,
    required bool last,
  }) => BrickBottomSheet.show<LayoutKeyAction>(
    context: context,
    title: AppLocalizations.of(context).remoteKey(key),
    builder: (_) => LayoutKeySheet(first: first, last: last),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!first)
          BrickListItem(
            title: l10n.layoutMoveUp,
            icon: Icons.arrow_upward,
            onTap: () => navigator.pop(LayoutKeyAction.earlier),
          ),
        if (!last)
          BrickListItem(
            title: l10n.layoutMoveDown,
            icon: Icons.arrow_downward,
            onTap: () => navigator.pop(LayoutKeyAction.later),
          ),
        BrickListItem(
          title: l10n.layoutHide,
          icon: Icons.visibility_off_outlined,
          onTap: () => navigator.pop(LayoutKeyAction.hide),
        ),
      ],
    );
  }
}
