import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/remote_controller.dart';
import 'package:brick_remote/features/devices/presentation/remote_extras.dart';
import 'package:brick_remote/features/devices/presentation/remote_key_text.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const List<List<RemoteKey>> _groups = [
  [RemoteKey.powerToggle, RemoteKey.powerOn, RemoteKey.powerOff],
  [RemoteKey.back, RemoteKey.home, RemoteKey.menu, RemoteKey.info],
  [RemoteKey.input, RemoteKey.captions],
  [
    RemoteKey.volumeDown,
    RemoteKey.mute,
    RemoteKey.volumeUp,
    RemoteKey.channelDown,
    RemoteKey.channelUp,
  ],
  [
    RemoteKey.previous,
    RemoteKey.rewind,
    RemoteKey.play,
    RemoteKey.pause,
    RemoteKey.playPause,
    RemoteKey.stop,
    RemoteKey.fastForward,
    RemoteKey.next,
  ],
  [
    RemoteKey.digit1,
    RemoteKey.digit2,
    RemoteKey.digit3,
    RemoteKey.digit4,
    RemoteKey.digit5,
    RemoteKey.digit6,
    RemoteKey.digit7,
    RemoteKey.digit8,
    RemoteKey.digit9,
    RemoteKey.digit0,
  ],
  [RemoteKey.red, RemoteKey.green, RemoteKey.yellow, RemoteKey.blue],
];

class RemoteKeypad extends ConsumerStatefulWidget {
  const new({required this.deviceId, required this.connection, super.key});

  final String deviceId;
  final ConnectionReady connection;

  @override
  ConsumerState<RemoteKeypad> createState() => _RemoteKeypadState();
}

class _RemoteKeypadState extends ConsumerState<RemoteKeypad> {
  DeviceFailure? _failure;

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
    final groups = [
      for (final group in _groups)
        [
          for (final key in group)
            if (keys.contains(key)) key,
        ],
    ].where((group) => group.isNotEmpty);
    final actions = _KeyActions(press: _press, hold: _hold, release: _release);
    return ListView(
      children: [
        if (failure != null)
          BrickStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: BrickTone.warning,
          ),
        RemoteExtras(deviceId: widget.deviceId, connection: widget.connection),
        _DirectionPad(keys: keys, actions: actions),
        for (final group in groups) ...[
          SizedBox(height: spacing.md),
          _KeyRow(keys: group, actions: actions),
        ],
      ],
    );
  }
}

class _DirectionPad extends StatelessWidget {
  const new({required this.keys, required this.actions});

  final Set<RemoteKey> keys;
  final _KeyActions actions;

  @override
  Widget build(BuildContext context) {
    final rows = [
      [null, RemoteKey.up, null],
      [RemoteKey.left, RemoteKey.select, RemoteKey.right],
      [null, RemoteKey.down, null],
    ];
    if (!rows.expand((row) => row).any(keys.contains)) {
      return const SizedBox.shrink();
    }
    final spacing = context.brick.spacing;
    return Column(
      children: [
        for (final row in rows)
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
