import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/messages/domain/entities/message_thread.dart';

class MockMessagesRepository {
  MockMessagesRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;

  Future<List<MessageThread>> getThreads() async {
    final json = await _dataSource.loadJson(AssetPaths.messages);
    return (json['threads'] as List<dynamic>)
        .map(
          (e) => MessageThread(
            id: e['id'] as String,
            senderName: e['senderName'] as String,
            preview: e['preview'] as String,
            timestamp: e['timestamp'] as String,
            unread: e['unread'] as bool? ?? false,
            avatarUrl: e['avatarUrl'] as String?,
          ),
        )
        .toList();
  }
}
