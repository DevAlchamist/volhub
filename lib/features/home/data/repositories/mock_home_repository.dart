import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/home/domain/entities/opportunity.dart';

class MockHomeRepository {
  MockHomeRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;

  Future<List<Category>> getCategories() async {
    final json = await _dataSource.loadJson(AssetPaths.categories);
    return (json['categories'] as List<dynamic>)
        .map(
          (e) => Category(
            id: e['id'] as String,
            name: e['name'] as String,
          ),
        )
        .toList();
  }

  Future<List<Opportunity>> getOpportunities() async {
    final json = await _dataSource.loadJson(AssetPaths.opportunities);
    return (json['opportunities'] as List<dynamic>)
        .map(
          (e) => Opportunity(
            id: e['id'] as String,
            title: e['title'] as String,
            description: e['description'] as String,
            slotsLabel: e['slotsLabel'] as String,
            eventId: e['eventId'] as String,
          ),
        )
        .toList();
  }
}
