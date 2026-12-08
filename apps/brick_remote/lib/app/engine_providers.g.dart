// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'engine_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(databaseKeyStore)
final databaseKeyStoreProvider = DatabaseKeyStoreProvider._();

final class DatabaseKeyStoreProvider
    extends
        $FunctionalProvider<
          DatabaseKeyStore,
          DatabaseKeyStore,
          DatabaseKeyStore
        >
    with $Provider<DatabaseKeyStore> {
  DatabaseKeyStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'databaseKeyStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$databaseKeyStoreHash();

  @$internal
  @override
  $ProviderElement<DatabaseKeyStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DatabaseKeyStore create(Ref ref) {
    return databaseKeyStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DatabaseKeyStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DatabaseKeyStore>(value),
    );
  }
}

String _$databaseKeyStoreHash() => r'7d62ddbdc115ff99c4bb2700acd9ef793b48ccea';

@ProviderFor(remoteEngine)
final remoteEngineProvider = RemoteEngineProvider._();

final class RemoteEngineProvider
    extends
        $FunctionalProvider<
          AsyncValue<RemoteEngine>,
          RemoteEngine,
          FutureOr<RemoteEngine>
        >
    with $FutureModifier<RemoteEngine>, $FutureProvider<RemoteEngine> {
  RemoteEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remoteEngineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remoteEngineHash();

  @$internal
  @override
  $FutureProviderElement<RemoteEngine> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RemoteEngine> create(Ref ref) {
    return remoteEngine(ref);
  }
}

String _$remoteEngineHash() => r'b5d4f1b3ce8237088ee1b552949cd6ef6a4f6335';
