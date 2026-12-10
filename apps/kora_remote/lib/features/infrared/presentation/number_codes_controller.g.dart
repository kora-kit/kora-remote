// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'number_codes_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NumberCodesController)
final numberCodesControllerProvider = NumberCodesControllerProvider._();

final class NumberCodesControllerProvider
    extends $NotifierProvider<NumberCodesController, NumberCodesState> {
  NumberCodesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'numberCodesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$numberCodesControllerHash();

  @$internal
  @override
  NumberCodesController create() => NumberCodesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NumberCodesState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NumberCodesState>(value),
    );
  }
}

String _$numberCodesControllerHash() =>
    r'd6fc8886037cb626b19b4a9d40693a6eb49e8a22';

abstract class _$NumberCodesController extends $Notifier<NumberCodesState> {
  NumberCodesState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NumberCodesState, NumberCodesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NumberCodesState, NumberCodesState>,
              NumberCodesState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
