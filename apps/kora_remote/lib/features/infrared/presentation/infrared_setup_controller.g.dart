// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'infrared_setup_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(InfraredSetupController)
final infraredSetupControllerProvider = InfraredSetupControllerProvider._();

final class InfraredSetupControllerProvider
    extends $NotifierProvider<InfraredSetupController, InfraredSetupState> {
  InfraredSetupControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'infraredSetupControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$infraredSetupControllerHash();

  @$internal
  @override
  InfraredSetupController create() => InfraredSetupController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InfraredSetupState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InfraredSetupState>(value),
    );
  }
}

String _$infraredSetupControllerHash() =>
    r'70aac66a2d54d46083f66d810b3c9037cb51a58d';

abstract class _$InfraredSetupController extends $Notifier<InfraredSetupState> {
  InfraredSetupState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InfraredSetupState, InfraredSetupState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InfraredSetupState, InfraredSetupState>,
              InfraredSetupState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
