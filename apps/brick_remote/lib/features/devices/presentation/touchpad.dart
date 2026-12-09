import 'dart:async';

import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/touchpad.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class Touchpad extends StatefulWidget {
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
  State<Touchpad> createState() => _TouchpadState();
}

class _TouchpadState extends State<Touchpad> {
  _Stroke? _stroke;

  Drag? _begin(Offset _) {
    if (_stroke != null) return null;
    return _stroke = _Stroke(this);
  }

  void _finish(_Stroke stroke) {
    if (identical(_stroke, stroke)) _stroke = null;
  }

  @override
  void dispose() {
    _stroke?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final l10n = AppLocalizations.of(context);
    final canSelect = widget.keys.contains(RemoteKey.select);
    return Semantics(
      label: l10n.remoteTouchpadLabel,
      button: canSelect,
      excludeSemantics: true,
      onTap: canSelect ? () => widget.press(RemoteKey.select) : null,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (recognizer) => recognizer.onTap = canSelect
                    ? () => widget.press(RemoteKey.select)
                    : null,
              ),
          ImmediateMultiDragGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<
                ImmediateMultiDragGestureRecognizer
              >(
                ImmediateMultiDragGestureRecognizer.new,
                (recognizer) => recognizer.onStart = _begin,
              ),
        },
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tokens.colors.surfaceRaised,
              border: Border.all(color: tokens.colors.outline),
              borderRadius: tokens.radius.large,
            ),
            child: CustomPaint(
              painter: _DotGrid(
                color: tokens.colors.outline,
                gap: tokens.spacing.md + tokens.spacing.xs,
                radius: tokens.spacing.xxs,
              ),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(tokens.spacing.md),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.colors.surfaceContainerHigh,
                      borderRadius: tokens.radius.pill,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacing.md,
                        vertical: tokens.spacing.sm,
                      ),
                      child: Text(
                        l10n.remoteTouchpadHint,
                        textAlign: TextAlign.center,
                        style: tokens.typography.mono.copyWith(
                          color: tokens.colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotGrid extends CustomPainter {
  const new({required this.color, required this.gap, required this.radius});

  final Color color;
  final double gap;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = gap; y < size.height; y += gap) {
      for (var x = gap; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGrid old) =>
      old.color != color || old.gap != gap || old.radius != radius;
}

class _Stroke extends Drag {
  new(this._pad);

  final _TouchpadState _pad;
  Offset _moved = Offset.zero;
  RemoteKey? _direction;
  Timer? _timer;
  bool _holding = false;

  Touchpad get _widget => _pad.widget;

  @override
  void update(DragUpdateDetails details) {
    _moved += details.delta;
    if (_direction != null) return;
    final key = swipeKey(_moved.dx, _moved.dy);
    if (key == null || !_widget.keys.contains(key)) return;
    _direction = key;
    _timer = Timer(holdAfterSwipe, () {
      _holding = true;
      _widget.hold(key);
    });
  }

  @override
  void end(DragEndDetails details) {
    stop();
    final key = _direction;
    if (key != null && _holding) {
      _widget.release(key);
    } else if (key != null) {
      _widget.press(key);
    }
    _pad._finish(this);
  }

  @override
  void cancel() {
    stop();
    final key = _direction;
    if (_holding && key != null) _widget.release(key);
    _pad._finish(this);
  }

  void stop() => _timer?.cancel();
}
