import 'package:freezed_annotation/freezed_annotation.dart';

part 'engine_status.freezed.dart';

@freezed
abstract class EngineStatus with _$EngineStatus {
  const factory({required String version, required int schemaVersion}) =
      _EngineStatus;
}
