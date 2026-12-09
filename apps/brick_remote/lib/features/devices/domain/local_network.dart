enum NetworkAccess { notRequired, granted, ask, denied }

abstract interface class LocalNetwork {
  Future<NetworkAccess> access();

  Future<NetworkAccess> request();

  Future<void> openSettings();

  Future<void> beginSearch();

  Future<void> endSearch();
}

extension NetworkAccessAllowed on NetworkAccess {
  bool get allowed =>
      this == NetworkAccess.notRequired || this == NetworkAccess.granted;
}
