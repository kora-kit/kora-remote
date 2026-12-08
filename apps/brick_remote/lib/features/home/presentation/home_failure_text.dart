import 'package:brick_remote/features/home/domain/home_failure.dart';
import 'package:brick_remote/l10n/app_localizations.dart';

extension HomeFailureText on AppLocalizations {
  String homeFailure(HomeFailure failure) => switch (failure) {
    HomeLocked() => homeFailureLocked,
    HomeNewerData() => homeFailureNewerData,
    HomeUnexpected(:final code) => homeFailureUnexpected(code),
  };
}
