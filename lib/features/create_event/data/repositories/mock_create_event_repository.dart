import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/create_event/domain/entities/create_event_draft.dart';

class MockCreateEventRepository {
  MockCreateEventRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;

  Future<CreateEventDraft> loadSeedDraft() async {
    final json = await _dataSource.loadJson(AssetPaths.createEventDraft);
    return CreateEventDraft(
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      eventType: json['eventType'] as String? ?? 'volunteer',
      startDate: json['startDate'] as String? ?? '',
      startTime: json['startTime'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      location: json['location'] as String? ?? '',
      description: json['description'] as String? ?? '',
      roles: (json['roles'] as List<dynamic>?)
              ?.map(
                (e) => DraftRole(
                  title: e['title'] as String,
                  description: e['description'] as String,
                  slots: e['slots'] as int,
                  skills: (e['skills'] as List<dynamic>).cast<String>(),
                ),
              )
              .toList() ??
          [],
      requirements:
          (json['requirements'] as List<dynamic>?)?.cast<String>() ?? [],
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      visibility: json['visibility'] as String? ?? 'public',
    );
  }
}
