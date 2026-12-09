import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/presentation/remote_key_text.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

enum RemoteKeyLook { raised, ghost, accent }

class RemoteKeyButton extends StatelessWidget {
  const new({
    required this.remoteKey,
    required this.onPress,
    required this.onHold,
    required this.onRelease,
    this.look = RemoteKeyLook.raised,
    super.key,
  });

  final RemoteKey remoteKey;
  final VoidCallback onPress;
  final VoidCallback onHold;
  final VoidCallback onRelease;
  final RemoteKeyLook look;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final label = AppLocalizations.of(context).remoteKey(remoteKey);
    final icon = remoteKeyIcon(remoteKey);
    final (fill, ink) = switch (look) {
      RemoteKeyLook.raised => (colors.surfaceRaised, colors.onSurface),
      RemoteKeyLook.ghost => (Colors.transparent, colors.onSurface),
      RemoteKeyLook.accent => (colors.primary, colors.onPrimary),
    };
    final radius = look == RemoteKeyLook.accent
        ? tokens.radius.pill
        : tokens.radius.card;
    return GestureDetector(
      onLongPressStart: (_) {
        BrickPressable.feedback(BrickHapticKind.impact);
        onHold();
      },
      onLongPressEnd: (_) => onRelease(),
      onLongPressCancel: onRelease,
      child: BrickPressable(
        onTap: onPress,
        semanticLabel: label,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(color: fill, borderRadius: radius),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: tokens.spacing.xxxl,
              minWidth: tokens.spacing.xxxl,
            ),
            child: ExcludeSemantics(
              child: Padding(
                padding: EdgeInsets.all(tokens.spacing.xs),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null)
                      Icon(icon, color: ink, size: tokens.spacing.lg),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (icon == null
                                  ? tokens.typography.heading
                                  : tokens.typography.caption)
                              .copyWith(
                                color: icon == null
                                    ? ink
                                    : ink.withValues(alpha: 0.75),
                              ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
