import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_remote/app/result.dart';
import 'package:kora_remote/features/devices/domain/device_failure.dart';
import 'package:kora_ui/kora_ui.dart';

KoraLoadState<T> loadState<T>(AsyncValue<Result<T, DeviceFailure>> value) =>
    switch (value) {
      AsyncData(value: Ok(:final value)) => KoraLoaded(value),
      AsyncData(value: Err(:final failure)) => KoraLoadFailed(failure),
      AsyncError() => const KoraLoadFailed(DeviceUnexpected('app.unexpected')),
      AsyncLoading() => const KoraLoading(),
    };
