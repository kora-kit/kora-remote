import 'package:brick_remote/features/devices/domain/remote_key.dart';

const double swipeDistance = 48;

const Duration holdAfterSwipe = Duration(milliseconds: 400);

const Set<RemoteKey> touchpadKeys = {
  RemoteKey.up,
  RemoteKey.down,
  RemoteKey.left,
  RemoteKey.right,
  RemoteKey.select,
};

RemoteKey? swipeKey(double dx, double dy) {
  if (dx * dx + dy * dy < swipeDistance * swipeDistance) return null;
  if (dx.abs() >= dy.abs()) return dx > 0 ? RemoteKey.right : RemoteKey.left;
  return dy > 0 ? RemoteKey.down : RemoteKey.up;
}
