import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/key_layout.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/touchpad.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/key_blocks.dart';
import 'package:brick_remote/features/devices/presentation/layout_controller.dart';
import 'package:brick_remote/features/devices/presentation/remote_controller.dart';
import 'package:brick_remote/features/devices/presentation/remote_extras.dart';
import 'package:brick_remote/features/devices/presentation/remote_key_text.dart';
import 'package:brick_remote/features/devices/presentation/touchpad.dart';
import 'package:brick_remote/features/sleep/presentation/sleep_banner.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RemoteKeypad extends ConsumerStatefulWidget {
  const new({required this.deviceId, required this.connection, super.key});

  final String deviceId;
  final ConnectionReady connection;

  @override
  ConsumerState<RemoteKeypad> createState() => _RemoteKeypadState();
}

class _RemoteKeypadState extends ConsumerState<RemoteKeypad> {
  DeviceFailure? _failure;
  bool _touchpad = false;

  RemoteController get _remote =>
      ref.read(remoteControllerProvider(widget.deviceId).notifier);

  Future<void> _press(RemoteKey key) async {
    final failure = await _remote.press(key);
    if (mounted) setState(() => _failure = failure);
  }

  Future<void> _hold(RemoteKey key) async {
    final failure = await _remote.hold(key);
    if (mounted) setState(() => _failure = failure);
  }

  void _release(RemoteKey key) => _remote.release(key);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final failure = _failure;
    final keys = widget.connection.keys;
    if (keys.isEmpty) {
      return BrickEmptyState(
        icon: Icons.settings_remote_outlined,
        title: l10n.remoteNoKeysTitle,
        message: l10n.remoteNoKeysMessage,
      );
    }
    final layout =
        ref.watch(layoutControllerProvider(widget.deviceId)).value ??
        const KeyLayout();
    final blocks = keyBlocks(layout.arrange(keys));
    final actions = _KeyActions(press: _press, hold: _hold, release: _release);
    return ListView(
      children: [
        if (failure != null)
          BrickStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: BrickTone.warning,
          ),
        if (!widget.connection.infrared) SleepBanner(deviceId: widget.deviceId),
        RemoteExtras(deviceId: widget.deviceId, connection: widget.connection),
        if (keys.any(touchpadKeys.contains)) ...[
          BrickSegmentedChoice<bool>(
            segments: [
              BrickSegment(value: false, label: l10n.remoteModeButtons),
              BrickSegment(value: true, label: l10n.remoteModeTouchpad),
            ],
            selected: _touchpad,
            onChanged: (value) => setState(() => _touchpad = value),
          ),
          SizedBox(height: spacing.md),
        ],
        for (final block in blocks) ...[
          switch (block) {
            DirectionBlock(:final keys) when _touchpad => _TouchpadBlock(
              keys: keys,
              actions: actions,
            ),
            DirectionBlock(:final keys) => _KeyGrid(
              grid: directionGrid,
              keys: keys,
              actions: actions,
            ),
            NumberBlock(:final keys) => _KeyGrid(
              grid: numberGrid,
              keys: keys,
              actions: actions,
            ),
            RowBlock(:final keys) => _KeyRow(keys: keys, actions: actions),
          },
          SizedBox(height: spacing.md),
        ],
      ],
    );
  }
}

class _KeyGrid extends StatelessWidget {
  const new({required this.grid, required this.keys, required this.actions});

  final List<List<RemoteKey?>> grid;
  final Set<RemoteKey> keys;
  final _KeyActions actions;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return Column(
      children: [
        for (final row in grid)
          if (row.any(keys.contains))
            Padding(
              padding: EdgeInsets.only(bottom: spacing.xs),
              child: Row(
                children: [
                  for (final key in row)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: spacing.xxs),
                        child: key != null && keys.contains(key)
                            ? _KeyButton(remoteKey: key, actions: actions)
                            : const SizedBox.shrink(),
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}

class _TouchpadBlock extends StatelessWidget {
  const new({required this.keys, required this.actions});

  final Set<RemoteKey> keys;
  final _KeyActions actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Touchpad(
          keys: keys,
          press: actions.press,
          hold: actions.hold,
          release: actions.release,
        ),
        SizedBox(height: context.brick.spacing.sm),
        _KeyRow(
          keys: [
            for (final key in touchpadKeys)
              if (keys.contains(key)) key,
          ],
          actions: actions,
        ),
      ],
    );
  }
}

class _KeyRow extends StatelessWidget {
  const new({required this.keys, required this.actions});

  final List<RemoteKey> keys;
  final _KeyActions actions;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return Wrap(
      spacing: spacing.xs,
      runSpacing: spacing.xs,
      alignment: WrapAlignment.center,
      children: [
        for (final key in keys) _KeyButton(remoteKey: key, actions: actions),
      ],
    );
  }
}

class _KeyActions {
  const new({required this.press, required this.hold, required this.release});

  final ValueChanged<RemoteKey> press;
  final ValueChanged<RemoteKey> hold;
  final ValueChanged<RemoteKey> release;
}

class _KeyButton extends StatelessWidget {
  const new({required this.remoteKey, required this.actions});

  final RemoteKey remoteKey;
  final _KeyActions actions;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: GestureDetector(
        onLongPressStart: (_) => actions.hold(remoteKey),
        onLongPressEnd: (_) => actions.release(remoteKey),
        onLongPressCancel: () => actions.release(remoteKey),
        child: BrickButton(
          label: AppLocalizations.of(context).remoteKey(remoteKey),
          icon: remoteKeyIcon(remoteKey),
          variant: remoteKey == RemoteKey.select
              ? BrickButtonVariant.primary
              : BrickButtonVariant.secondary,
          onPressed: () => actions.press(remoteKey),
        ),
      ),
    );
  }
}
