// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'listed_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ListedController)
final listedControllerProvider = ListedControllerFamily._();

final class ListedControllerProvider
    extends
        $AsyncNotifierProvider<
          ListedController,
          Result<List<ListedItem>, DeviceFailure>
        > {
  ListedControllerProvider._({
    required ListedControllerFamily super.from,
    required (String, ListedKind) super.argument,
  }) : super(
         retry: null,
         name: r'listedControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$listedControllerHash();

  @override
  String toString() {
    return r'listedControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  ListedController create() => ListedController();

  @override
  bool operator ==(Object other) {
    return other is ListedControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$listedControllerHash() => r'ef9151b1fdac19dd2b011b01a6a4bb7bc499f8c9';

final class ListedControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ListedController,
          AsyncValue<Result<List<ListedItem>, DeviceFailure>>,
          Result<List<ListedItem>, DeviceFailure>,
          FutureOr<Result<List<ListedItem>, DeviceFailure>>,
          (String, ListedKind)
        > {
  ListedControllerFamily._()
    : super(
        retry: null,
        name: r'listedControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ListedControllerProvider call(String deviceId, ListedKind kind) =>
      ListedControllerProvider._(argument: (deviceId, kind), from: this);

  @override
  String toString() => r'listedControllerProvider';
}

abstract class _$ListedController
    extends $AsyncNotifier<Result<List<ListedItem>, DeviceFailure>> {
  late final _$args = ref.$arg as (String, ListedKind);
  String get deviceId => _$args.$1;
  ListedKind get kind => _$args.$2;

  FutureOr<Result<List<ListedItem>, DeviceFailure>> build(
    String deviceId,
    ListedKind kind,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<List<ListedItem>, DeviceFailure>>,
              Result<List<ListedItem>, DeviceFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<List<ListedItem>, DeviceFailure>>,
                Result<List<ListedItem>, DeviceFailure>
              >,
              AsyncValue<Result<List<ListedItem>, DeviceFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
