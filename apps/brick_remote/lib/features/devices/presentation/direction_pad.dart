import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/key_blocks.dart';
import 'package:brick_remote/features/devices/presentation/remote_key_button.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class DirectionPad extends StatelessWidget {
  const new({
    required this.keys,
    required this.press,
    required this.hold,
    required this.release,
    super.key,
  });

  final Set<RemoteKey> keys;
  final ValueChanged<RemoteKey> press;
  final ValueChanged<RemoteKey> hold;
  final ValueChanged<RemoteKey> release;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: tokens.spacing.ring * 2),
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tokens.colors.surfaceRaised,
              border: Border.all(color: tokens.colors.outline),
            ),
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.sm),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final row in directionGrid)
                    Expanded(
                      child: Row(
                        children: [
                          for (final key in row)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.all(tokens.spacing.xxs),
                                child: key != null && keys.contains(key)
                                    ? RemoteKeyButton(
                                        remoteKey: key,
                                        onPress: () => press(key),
                                        onHold: () => hold(key),
                                        onRelease: () => release(key),
                                        look: key == RemoteKey.select
                                            ? RemoteKeyLook.accent
                                            : RemoteKeyLook.ghost,
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
