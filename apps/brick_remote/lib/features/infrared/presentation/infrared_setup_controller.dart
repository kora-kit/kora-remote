import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/devices/presentation/devices_controller.dart';
import 'package:brick_remote/features/infrared/data/infrared_providers.dart';
import 'package:brick_remote/features/infrared/domain/code_file_source.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'infrared_setup_controller.freezed.dart';
part 'infrared_setup_controller.g.dart';

enum TestAnswer { responded, nothing }

@freezed
abstract class InfraredSetupState with _$InfraredSetupState {
  const factory({
    CodeSet? codeSet,
    @Default(false) bool alreadyPresent,
    @Default(false) bool busy,
    CodeSetImport? rejected,
    DeviceFailure? failure,
    RemoteKey? tested,
    TestAnswer? answer,
  }) = _InfraredSetupState;
}

@riverpod
class InfraredSetupController extends _$InfraredSetupController {
  @override
  InfraredSetupState build() => const InfraredSetupState();

  Future<void> choose() async {
    state = state.copyWith(busy: true, rejected: null, failure: null);
    final picked = await ref.read(codeFileSourceProvider).pick();
    switch (picked) {
      case PickCancelled():
        state = state.copyWith(busy: false);
      case PickTooLarge():
        state = state.copyWith(busy: false, rejected: const CodeSetTooLarge());
      case PickedBytes(:final bytes):
        final result = await ref.read(infraredRepositoryProvider).import(bytes);
        state = switch (result) {
          Ok(value: CodeSetImported(:final codeSet, :final alreadyPresent)) =>
            InfraredSetupState(
              codeSet: codeSet,
              alreadyPresent: alreadyPresent,
            ),
          Ok(:final value) => state.copyWith(busy: false, rejected: value),
          Err(:final failure) => state.copyWith(busy: false, failure: failure),
        };
    }
  }

  Future<void> test(RemoteKey key) async {
    final codeSet = state.codeSet;
    if (codeSet == null) return;
    state = state.copyWith(busy: true, failure: null, answer: null);
    final result = await ref
        .read(infraredRepositoryProvider)
        .testPress(codeSet.id, key);
    state = state.copyWith(
      busy: false,
      tested: result is Ok ? key : null,
      failure: switch (result) {
        Ok() => null,
        Err(:final failure) => failure,
      },
    );
  }

  void answer(TestAnswer answer) => state = state.copyWith(answer: answer);

  void use(CodeSet codeSet) => state = InfraredSetupState(codeSet: codeSet);

  void chooseAnother() => state = const InfraredSetupState();

  Future<Result<SavedDevice, DeviceFailure>?> save(String name) async {
    final codeSet = state.codeSet;
    if (codeSet == null) return null;
    state = state.copyWith(busy: true, failure: null);
    final result = await ref
        .read(infraredRepositoryProvider)
        .addDevice(
          name: name.trim().isEmpty ? codeSet.name : name,
          codeSetId: codeSet.id,
        );
    state = state.copyWith(
      busy: false,
      failure: switch (result) {
        Ok() => null,
        Err(:final failure) => failure,
      },
    );
    if (result is Ok) ref.invalidate(devicesControllerProvider);
    return result;
  }
}
