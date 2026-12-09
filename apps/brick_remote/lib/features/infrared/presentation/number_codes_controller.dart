import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/infrared/data/infrared_providers.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/domain/number_code.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'number_codes_controller.freezed.dart';
part 'number_codes_controller.g.dart';

@freezed
abstract class NumberCodesState with _$NumberCodesState {
  const factory({
    @Default(<EnteredCode>[]) List<EnteredCode> entries,
    @Default(false) bool busy,
    NumberCodeCheck? refused,
    CodeSetImport? rejected,
    DeviceFailure? failure,
  }) = _NumberCodesState;
}

@riverpod
class NumberCodesController extends _$NumberCodesController {
  @override
  NumberCodesState build() => const NumberCodesState();

  Future<bool> add(RemoteKey key, String text) async {
    state = state.copyWith(busy: true, refused: null, failure: null);
    final result = await ref
        .read(infraredRepositoryProvider)
        .checkNumberCode(text.trim());
    if (!ref.mounted) return false;
    switch (result) {
      case Ok(value: NumberCodeReady(:final unsendable)):
        state = state.copyWith(
          busy: false,
          entries: [
            for (final entry in state.entries)
              if (entry.key != key) entry,
            EnteredCode(key: key, text: text.trim(), unsendable: unsendable),
          ],
        );
        return true;
      case Ok(:final value):
        state = state.copyWith(busy: false, refused: value);
      case Err(:final failure):
        state = state.copyWith(busy: false, failure: failure);
    }
    return false;
  }

  void remove(RemoteKey key) => state = state.copyWith(
    entries: [
      for (final entry in state.entries)
        if (entry.key != key) entry,
    ],
  );

  Future<CodeSet?> save({
    required String name,
    required String source,
    required String licence,
  }) async {
    state = state.copyWith(busy: true, rejected: null, failure: null);
    final result = await ref
        .read(infraredRepositoryProvider)
        .createCodeSet(
          name: name,
          source: source,
          licence: licence,
          codes: state.entries,
        );
    if (!ref.mounted) return null;
    switch (result) {
      case Ok(value: CodeSetImported(:final codeSet)):
        state = state.copyWith(busy: false);
        return codeSet;
      case Ok(:final value):
        state = state.copyWith(busy: false, rejected: value);
      case Err(:final failure):
        state = state.copyWith(busy: false, failure: failure);
    }
    return null;
  }
}
