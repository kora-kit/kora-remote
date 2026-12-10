import 'package:kora_remote/features/devices/domain/remote_key.dart';
import 'package:kora_remote/features/devices/presentation/remote_key_text.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class KeyChoiceSheet extends StatelessWidget {
  const new({super.key});

  static Future<RemoteKey?> show(BuildContext context) =>
      KoraBottomSheet.show<RemoteKey>(
        context: context,
        title: AppLocalizations.of(context).irCodeKeyTitle,
        builder: (_) => const KeyChoiceSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final key in RemoteKey.values)
          KoraListItem(
            title: l10n.remoteKey(key),
            onTap: () => navigator.pop(key),
          ),
      ],
    );
  }
}
