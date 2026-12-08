import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

BrickLoadState<T> loadState<T>(AsyncValue<Result<T, DeviceFailure>> value) =>
    switch (value) {
      AsyncData(value: Ok(:final value)) => BrickLoaded(value),
      AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
      AsyncError() => const BrickLoadFailed(DeviceUnexpected('app.unexpected')),
      AsyncLoading() => const BrickLoading(),
    };
