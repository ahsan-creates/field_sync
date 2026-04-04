import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_item.freezed.dart';
part 'sync_item.g.dart';

enum SyncItemType { observation, photo, projectUpdate }

enum SyncStatus { pending, syncing, completed, synced, failed }

@freezed
abstract class SyncItem with _$SyncItem {
  const factory SyncItem({
    required String id,
    required String recordId,
    required SyncItemType type,
    required SyncStatus status,
    required DateTime createdAt,
    @Default(0) int retryCount,
    String? errorMessage,
  }) = _SyncItem;

  factory SyncItem.fromJson(Map<String, dynamic> json) =>
      _$SyncItemFromJson(json);
}
