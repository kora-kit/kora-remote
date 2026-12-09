import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/presentation/infrared_setup_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';

extension SetupProblemText on AppLocalizations {
  String? setupProblem(InfraredSetupState state) {
    if (state.failure case final failure?) return deviceFailure(failure);
    return switch (state.rejected) {
      null || CodeSetImported() => null,
      CodeSetTooLarge() => irFileTooLarge,
      CodeSetNotReadable() => irFileNotReadable,
      CodeSetNewer(:final version) => irFileNewer(version),
      CodeSetInvalid(:final code?, :final field) => irFileInvalidCode(
        code + 1,
        field,
      ),
      CodeSetInvalid(:final field) => irFileInvalid(field),
    };
  }
}
