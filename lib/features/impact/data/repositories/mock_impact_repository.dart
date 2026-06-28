import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/impact/domain/entities/impact_data.dart';

class MockImpactRepository {
  MockImpactRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;

  Future<ImpactData> load() async {
    final json = await _dataSource.loadJson(AssetPaths.impact);
    final s = json['summary'] as Map<String, dynamic>;
    return ImpactData(
      summary: ImpactSummary(
        totalHours: s['totalHours'] as int,
        eventCount: s['eventCount'] as int,
        applicationCount: s['applicationCount'] as int,
        categories: (s['categories'] as List<dynamic>).cast<String>(),
      ),
      monthlyHours: (json['monthlyHours'] as List<dynamic>)
          .map(
            (e) => MonthlyHours(
              month: e['month'] as String,
              hours: e['hours'] as int,
            ),
          )
          .toList(),
      badges: (json['badges'] as List<dynamic>)
          .map(
            (e) => Badge(
              id: e['id'] as String,
              title: e['title'] as String,
              subtitle: e['subtitle'] as String,
              icon: e['icon'] as String,
              color: e['color'] as String,
            ),
          )
          .toList(),
      volunteerLog: (json['volunteerLog'] as List<dynamic>)
          .map(
            (e) => VolunteerLogEntry(
              id: e['id'] as String,
              title: e['title'] as String,
              dateLabel: e['dateLabel'] as String,
              hours: e['hours'] as int,
              icon: e['icon'] as String,
            ),
          )
          .toList(),
    );
  }
}
