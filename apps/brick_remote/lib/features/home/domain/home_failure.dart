sealed class HomeFailure {
  const new();
}

final class HomeLocked extends HomeFailure {
  const new();
}

final class HomeNewerData extends HomeFailure {
  const new();
}

final class HomeUnexpected extends HomeFailure {
  const new(this.code);

  final String code;
}
