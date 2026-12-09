import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/data/data/data_providers.dart';
import 'package:brick_remote/features/data/domain/user_data.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/presentation/devices_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'data_controller.g.dart';

sealed class DataNotice {
  const new();
}

final class DataExported extends DataNotice {
  const new();
}

final class DataImportFinished extends DataNotice {
  const new(this.outcome);

  final DataImportOutcome outcome;
}

final class DataFailed extends DataNotice {
  const new(this.failure);

  final DeviceFailure failure;
}

final class DataState {
  const new({this.busy = false, this.notice});

  final bool busy;
  final DataNotice? notice;
}

@riverpod
class DataController extends _$DataController {
  @override
  DataState build() => const DataState();

  Future<void> export() async {
    state = const DataState(busy: true);
    final result = await ref.read(userDataRepositoryProvider).export();
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value):
        final saved = await ref
            .read(dataFileStoreProvider)
            .save(exportFileName, value);
        if (!ref.mounted) return;
        state = DataState(notice: saved ? const DataExported() : null);
      case Err(:final failure):
        state = DataState(notice: DataFailed(failure));
    }
  }

  Future<void> import() async {
    state = const DataState(busy: true);
    final picked = await ref.read(dataFileStoreProvider).pick();
    if (!ref.mounted) return;
    switch (picked) {
      case DataPickCancelled():
        state = const DataState();
      case DataPickTooLarge():
        state = const DataState(notice: DataImportFinished(DataFileTooLarge()));
      case DataPicked(:final bytes):
        final result = await ref.read(userDataRepositoryProvider).import(bytes);
        if (!ref.mounted) return;
        state = DataState(
          notice: switch (result) {
            Ok(:final value) => DataImportFinished(value),
            Err(:final failure) => DataFailed(failure),
          },
        );
        ref.invalidate(devicesControllerProvider);
    }
  }
}
