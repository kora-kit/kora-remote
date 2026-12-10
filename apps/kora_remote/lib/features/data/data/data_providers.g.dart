// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(userDataRepository)
final userDataRepositoryProvider = UserDataRepositoryProvider._();

final class UserDataRepositoryProvider
    extends
        $FunctionalProvider<
          UserDataRepository,
          UserDataRepository,
          UserDataRepository
        >
    with $Provider<UserDataRepository> {
  UserDataRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userDataRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userDataRepositoryHash();

  @$internal
  @override
  $ProviderElement<UserDataRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UserDataRepository create(Ref ref) {
    return userDataRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserDataRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserDataRepository>(value),
    );
  }
}

String _$userDataRepositoryHash() =>
    r'bdd64a3b85936b679554c3ef2c27cd1c6f9250c7';

@ProviderFor(dataFileStore)
final dataFileStoreProvider = DataFileStoreProvider._();

final class DataFileStoreProvider
    extends $FunctionalProvider<DataFileStore, DataFileStore, DataFileStore>
    with $Provider<DataFileStore> {
  DataFileStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dataFileStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dataFileStoreHash();

  @$internal
  @override
  $ProviderElement<DataFileStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DataFileStore create(Ref ref) {
    return dataFileStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataFileStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DataFileStore>(value),
    );
  }
}

String _$dataFileStoreHash() => r'56e04c48c410f6f774f95e07904ac0c7aec7f74d';
