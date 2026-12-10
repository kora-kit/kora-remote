import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_remote/app/result.dart';
import 'package:kora_remote/features/devices/domain/device_connection.dart';
import 'package:kora_remote/features/devices/domain/device_failure.dart';
import 'package:kora_remote/features/devices/domain/key_layout.dart';
import 'package:kora_remote/features/devices/domain/remote_key.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/features/devices/presentation/layout_controller.dart';
import 'package:kora_remote/features/devices/presentation/layout_key_sheet.dart';
import 'package:kora_remote/features/devices/presentation/remote_controller.dart';
import 'package:kora_remote/features/devices/presentation/remote_key_text.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class LayoutScreen extends ConsumerStatefulWidget {
  const new({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends ConsumerState<LayoutScreen> {
  DeviceFailure? _failure;

  LayoutController get _layout =>
      ref.read(layoutControllerProvider(widget.deviceId).notifier);

  Future<void> _apply(Future<DeviceFailure?> change) async {
    final failure = await change;
    if (mounted) setState(() => _failure = failure);
  }

  Future<void> _edit(RemoteKey key, List<RemoteKey> shown) async {
    final index = shown.indexOf(key);
    final action = await LayoutKeySheet.show(
      context,
      key,
      first: index == 0,
      last: index == shown.length - 1,
    );
    final supported = _supported;
    await switch (action) {
      LayoutKeyAction.earlier => _apply(_layout.move(key, -1, supported)),
      LayoutKeyAction.later => _apply(_layout.move(key, 1, supported)),
      LayoutKeyAction.hide => _apply(_layout.hide(key)),
      null => Future<void>.value(),
    };
  }

  Set<RemoteKey> get _supported =>
      switch (ref.read(remoteControllerProvider(widget.deviceId))) {
        AsyncData(value: Ok(value: ConnectionReady(:final keys))) => keys,
        _ => const {},
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    ref.watch(remoteControllerProvider(widget.deviceId));
    final layout =
        ref.watch(layoutControllerProvider(widget.deviceId)).value ??
        const KeyLayout();
    final supported = _supported;
    final shown = layout.arrange(supported);
    final hidden = [
      for (final key in RemoteKey.values)
        if (supported.contains(key) && !shown.contains(key)) key,
    ];
    final failure = _failure;
    return KoraScaffold(
      title: l10n.layoutTitle,
      actions: [
        KoraButton(
          label: l10n.layoutReset,
          variant: KoraButtonVariant.quiet,
          onPressed: () => _apply(_layout.reset()),
        ),
      ],
      body: ListView(
        children: [
          if (failure != null)
            KoraStatusBanner(
              message: l10n.deviceFailure(failure),
              tone: KoraTone.warning,
            ),
          KoraSegmentedChoice<LayoutBase>(
            segments: [
              KoraSegment(value: LayoutBase.full, label: l10n.layoutBaseFull),
              KoraSegment(
                value: LayoutBase.compact,
                label: l10n.layoutBaseCompact,
              ),
              KoraSegment(value: LayoutBase.media, label: l10n.layoutBaseMedia),
            ],
            selected: layout.base,
            onChanged: (base) => _apply(_layout.chooseBase(base)),
          ),
          SizedBox(height: spacing.md),
          _Heading(text: l10n.layoutShown),
          for (final key in shown)
            KoraListItem(
              title: l10n.remoteKey(key),
              subtitle: l10n.layoutShownHint,
              icon: remoteKeyIcon(key),
              onTap: () => _edit(key, shown),
            ),
          if (hidden.isNotEmpty) ...[
            SizedBox(height: spacing.md),
            _Heading(text: l10n.layoutHidden),
            for (final key in hidden)
              KoraListItem(
                title: l10n.remoteKey(key),
                subtitle: l10n.layoutHiddenHint,
                icon: remoteKeyIcon(key),
                onTap: () => _apply(_layout.show(key, supported)),
              ),
          ],
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.sm,
          vertical: tokens.spacing.xs,
        ),
        child: Text(
          text,
          style: tokens.typography.label.copyWith(
            color: tokens.colors.onSurface,
          ),
        ),
      ),
    );
  }
}
