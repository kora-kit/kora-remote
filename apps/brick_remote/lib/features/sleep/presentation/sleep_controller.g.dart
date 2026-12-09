// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sleep_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SleepController)
final sleepControllerProvider = SleepControllerFamily._();

final class SleepControllerProvider
    extends $AsyncNotifierProvider<SleepController, SleepState> {
  SleepControllerProvider._({
    required SleepControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sleepControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sleepControllerHash();

  @override
  String toString() {
    return r'sleepControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SleepController create() => SleepController();

  @override
  bool operator ==(Object other) {
    return other is SleepControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sleepControllerHash() => r'a0d42795ba054ce5f27d8078789e01bdb440a869';

final class SleepControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          SleepController,
          AsyncValue<SleepState>,
          SleepState,
          FutureOr<SleepState>,
          String
        > {
  SleepControllerFamily._()
    : super(
        retry: null,
        name: r'sleepControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SleepControllerProvider call(String deviceId) =>
      SleepControllerProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'sleepControllerProvider';
}

abstract class _$SleepController extends $AsyncNotifier<SleepState> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  FutureOr<SleepState> build(String deviceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SleepState>, SleepState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SleepState>, SleepState>,
              AsyncValue<SleepState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
