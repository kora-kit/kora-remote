// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compatibility_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(compatFamilies)
final compatFamiliesProvider = CompatFamiliesProvider._();

final class CompatFamiliesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<List<DeviceFamily>, DeviceFailure>>,
          Result<List<DeviceFamily>, DeviceFailure>,
          FutureOr<Result<List<DeviceFamily>, DeviceFailure>>
        >
    with
        $FutureModifier<Result<List<DeviceFamily>, DeviceFailure>>,
        $FutureProvider<Result<List<DeviceFamily>, DeviceFailure>> {
  CompatFamiliesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'compatFamiliesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$compatFamiliesHash();

  @$internal
  @override
  $FutureProviderElement<Result<List<DeviceFamily>, DeviceFailure>>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<List<DeviceFamily>, DeviceFailure>> create(Ref ref) {
    return compatFamilies(ref);
  }
}

String _$compatFamiliesHash() => r'50bb6a2ffbfb2265e9271334bb809934aa347574';

@ProviderFor(compatAnswer)
final compatAnswerProvider = CompatAnswerFamily._();

final class CompatAnswerProvider
    extends
        $FunctionalProvider<
          AsyncValue<Result<Compatibility, DeviceFailure>>,
          Result<Compatibility, DeviceFailure>,
          FutureOr<Result<Compatibility, DeviceFailure>>
        >
    with
        $FutureModifier<Result<Compatibility, DeviceFailure>>,
        $FutureProvider<Result<Compatibility, DeviceFailure>> {
  CompatAnswerProvider._({
    required CompatAnswerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'compatAnswerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$compatAnswerHash();

  @override
  String toString() {
    return r'compatAnswerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Result<Compatibility, DeviceFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Result<Compatibility, DeviceFailure>> create(Ref ref) {
    final argument = this.argument as String;
    return compatAnswer(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CompatAnswerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$compatAnswerHash() => r'e48322749ede951d9e68af19133f462aae719010';

final class CompatAnswerFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Result<Compatibility, DeviceFailure>>,
          String
        > {
  CompatAnswerFamily._()
    : super(
        retry: null,
        name: r'compatAnswerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CompatAnswerProvider call(String family) =>
      CompatAnswerProvider._(argument: family, from: this);

  @override
  String toString() => r'compatAnswerProvider';
}
