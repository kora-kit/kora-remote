import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/remote_controller.dart';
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
  const new({required this.deviceId, required this.keys, super.key});

  final String deviceId;
  final Set<RemoteKey> keys;

  @override
  ConsumerState<RemoteKeypad> createState() => _RemoteKeypadState();
}

class _RemoteKeypadState extends ConsumerState<RemoteKeypad> {
  DeviceFailure? _failure;

  Future<void> _press(RemoteKey key) async {
    final failure = await ref
        .read(remoteControllerProvider(widget.deviceId).notifier)
        .press(key);
    if (mounted) setState(() => _failure = failure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final failure = _failure;
    final keys = widget.keys;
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
    return ListView(
      children: [
        if (failure != null)
          BrickStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: BrickTone.warning,
          ),
        _DirectionPad(keys: keys, onPress: _press),
        for (final group in groups) ...[
          SizedBox(height: spacing.md),
          _KeyRow(keys: group, onPress: _press),
        ],
      ],
    );
  }
}

class _DirectionPad extends StatelessWidget {
  const new({required this.keys, required this.onPress});

  final Set<RemoteKey> keys;
  final ValueChanged<RemoteKey> onPress;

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
                          ? _KeyButton(remoteKey: key, onPress: onPress)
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
  const new({required this.keys, required this.onPress});

  final List<RemoteKey> keys;
  final ValueChanged<RemoteKey> onPress;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return Wrap(
      spacing: spacing.xs,
      runSpacing: spacing.xs,
      alignment: WrapAlignment.center,
      children: [
        for (final key in keys) _KeyButton(remoteKey: key, onPress: onPress),
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  const new({required this.remoteKey, required this.onPress});

  final RemoteKey remoteKey;
  final ValueChanged<RemoteKey> onPress;

  @override
  Widget build(BuildContext context) {
    return BrickButton(
      label: AppLocalizations.of(context).remoteKey(remoteKey),
      icon: remoteKeyIcon(remoteKey),
      variant: remoteKey == RemoteKey.select
          ? BrickButtonVariant.primary
          : BrickButtonVariant.secondary,
      onPressed: () => onPress(remoteKey),
    );
  }
}
