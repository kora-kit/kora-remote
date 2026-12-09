import 'package:brick_remote/features/sleep/domain/screen_awake.dart';

class MemoryScreenAwake implements ScreenAwake {
  bool awake = false;

  @override
  Future<void> keep({required bool awake}) async => this.awake = awake;
}
