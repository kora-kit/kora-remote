import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/domain/number_code.dart';
import 'package:brick_remote/features/infrared/presentation/number_codes_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';

extension NumberCodeText on AppLocalizations {
  String? numberCodesProblem(NumberCodesState state) {
    if (state.failure case final failure?) return deviceFailure(failure);
    final refused = switch (state.refused) {
      null || NumberCodeReady() => null,
      NumberCodeInvalid(:final word) => irCodeInvalid(word + 1),
      NumberCodeUnsupported() => irCodeUnsupported,
    };
    if (refused != null) return refused;
    return switch (state.rejected) {
      null || CodeSetImported() => null,
      CodeSetTooLarge() => irFileTooLarge,
      CodeSetNotReadable() => irFileNotReadable,
      CodeSetNewer(:final version) => irFileNewer(version),
      CodeSetInvalid(:final code?) => irCodesInvalidKey(code + 1),
      CodeSetInvalid(:final field) => irFileInvalid(field),
    };
  }

  String enteredCodeStatus(EnteredCode code) => switch (code.unsendable) {
    null => irCodeSendable,
    final kind => deviceFailureKind(kind),
  };
}
