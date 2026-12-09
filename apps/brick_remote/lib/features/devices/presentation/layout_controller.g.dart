// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'layout_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LayoutController)
final layoutControllerProvider = LayoutControllerFamily._();

final class LayoutControllerProvider
    extends $AsyncNotifierProvider<LayoutController, KeyLayout> {
  LayoutControllerProvider._({
    required LayoutControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'layoutControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$layoutControllerHash();

  @override
  String toString() {
    return r'layoutControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LayoutController create() => LayoutController();

  @override
  bool operator ==(Object other) {
    return other is LayoutControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$layoutControllerHash() => r'a70a5a7c7e85c0371ef5d2bb2bab804557f212a0';

final class LayoutControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          LayoutController,
          AsyncValue<KeyLayout>,
          KeyLayout,
          FutureOr<KeyLayout>,
          String
        > {
  LayoutControllerFamily._()
    : super(
        retry: null,
        name: r'layoutControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LayoutControllerProvider call(String deviceId) =>
      LayoutControllerProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'layoutControllerProvider';
}

abstract class _$LayoutController extends $AsyncNotifier<KeyLayout> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  FutureOr<KeyLayout> build(String deviceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<KeyLayout>, KeyLayout>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<KeyLayout>, KeyLayout>,
              AsyncValue<KeyLayout>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
