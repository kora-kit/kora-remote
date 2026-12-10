// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DataController)
final dataControllerProvider = DataControllerProvider._();

final class DataControllerProvider
    extends $NotifierProvider<DataController, DataState> {
  DataControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dataControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dataControllerHash();

  @$internal
  @override
  DataController create() => DataController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DataState>(value),
    );
  }
}

String _$dataControllerHash() => r'0505c0d49b248f62de2566b04424c5f27a2f9760';

abstract class _$DataController extends $Notifier<DataState> {
  DataState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DataState, DataState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DataState, DataState>,
              DataState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
