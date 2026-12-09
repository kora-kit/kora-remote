import 'package:freezed_annotation/freezed_annotation.dart';

part 'saved_device.freezed.dart';

@freezed
abstract class SavedDevice with _$SavedDevice {
  const factory({
    required String id,
    required String name,
    String? address,
    @Default(false) bool infrared,
    @Default(false) bool bridge,
  }) = _SavedDevice;
}
