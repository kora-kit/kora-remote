import 'package:freezed_annotation/freezed_annotation.dart';

part 'listed_item.freezed.dart';

enum LaunchOutcome { launched, requested }

enum WakeOutcome { ready, gaveUp }

@freezed
abstract class ListedItem with _$ListedItem {
  const factory({required String name, required String reference}) =
      _ListedItem;
}
