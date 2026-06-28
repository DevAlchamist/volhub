import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/notifications/domain/entities/notification_item.dart';

class MockNotificationRepository {
  MockNotificationRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;

  Future<List<String>> getFilters() async {
    final json = await _dataSource.loadJson(AssetPaths.notifications);
    return (json['filters'] as List<dynamic>).cast<String>();
  }

  Future<List<NotificationSection>> getSections() async {
    final json = await _dataSource.loadJson(AssetPaths.notifications);
    return (json['sections'] as List<dynamic>)
        .map((section) {
          final items = (section['items'] as List<dynamic>)
              .map(
                (e) => NotificationItem(
                  id: e['id'] as String,
                  type: e['type'] as String,
                  title: e['title'] as String,
                  body: e['body'] as String,
                  timestamp: e['timestamp'] as String,
                  isRead: e['isRead'] as bool? ?? true,
                ),
              )
              .toList();
          return NotificationSection(
            label: section['label'] as String,
            items: items,
          );
        })
        .toList();
  }

  Future<void> markAllRead() async {}
}
