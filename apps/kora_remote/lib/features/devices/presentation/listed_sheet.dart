import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_remote/app/result.dart';
import 'package:kora_remote/features/devices/domain/device_failure.dart';
import 'package:kora_remote/features/devices/domain/listed_item.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/features/devices/presentation/listed_controller.dart';
import 'package:kora_remote/features/devices/presentation/load_state.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class ListedSheet extends ConsumerStatefulWidget {
  const new({required this.deviceId, required this.kind, super.key});

  final String deviceId;
  final ListedKind kind;

  static Future<void> show(
    BuildContext context,
    String deviceId,
    ListedKind kind,
  ) {
    final l10n = AppLocalizations.of(context);
    return KoraBottomSheet.show<void>(
      context: context,
      title: switch (kind) {
        ListedKind.apps => l10n.appsSheetTitle,
        ListedKind.inputs => l10n.inputsSheetTitle,
      },
      builder: (_) => ListedSheet(deviceId: deviceId, kind: kind),
    );
  }

  @override
  ConsumerState<ListedSheet> createState() => _ListedSheetState();
}

class _ListedSheetState extends ConsumerState<ListedSheet> {
  DeviceFailure? _failure;
  bool _requested = false;

  Future<void> _choose(ListedItem item) async {
    final provider = listedControllerProvider(widget.deviceId, widget.kind);
    final result = await ref.read(provider.notifier).choose(item);
    if (!mounted) return;
    switch (result) {
      case Ok(value: LaunchOutcome.launched):
        Navigator.of(context).pop();
      case Ok(value: LaunchOutcome.requested):
        setState(() => _requested = true);
      case Err(:final failure):
        setState(() => _failure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = listedControllerProvider(widget.deviceId, widget.kind);
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null)
          KoraStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: KoraTone.warning,
          )
        else if (_requested)
          KoraStatusBanner(message: l10n.appRequested),
        Flexible(
          child: KoraAsyncView<List<ListedItem>>(
            state: loadState(ref.watch(provider)),
            isEmpty: (items) => items.isEmpty,
            data: (_, items) => _Items(items: items, onChoose: _choose),
            empty: (_) => KoraEmptyState(title: l10n.listedEmpty),
            error: (_, failure) => KoraEmptyState(
              title: l10n.deviceFailure(failure),
              action: KoraButton(
                label: l10n.remoteRetry,
                variant: KoraButtonVariant.secondary,
                onPressed: () => ref.read(provider.notifier).reload(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Items extends StatelessWidget {
  const new({required this.items, required this.onChoose});

  final List<ListedItem> items;
  final ValueChanged<ListedItem> onChoose;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        for (final item in items)
          KoraListItem(title: item.name, onTap: () => onChoose(item)),
      ],
    );
  }
}
