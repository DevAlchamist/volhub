import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/settings/domain/entities/settings_section.dart';

class MockSettingsRepository {
  MockSettingsRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;
  final Map<String, bool> _toggles = {};

  Future<List<SettingsSection>> load() async {
    final json = await _dataSource.loadJson(AssetPaths.settings);
    return (json['sections'] as List<dynamic>).map((section) {
      final items = (section['items'] as List<dynamic>).map((e) {
        final id = e['id'] as String;
        if (e['type'] == 'toggle') {
          _toggles.putIfAbsent(id, () => e['value'] as bool? ?? false);
        }
        return SettingsItem(
          id: id,
          title: e['title'] as String,
          type: e['type'] as String,
          subtitle: e['subtitle'] as String?,
          trailing: e['trailing'] as String?,
          icon: e['icon'] as String?,
          value: _toggles[id],
        );
      }).toList();
      return SettingsSection(
        id: section['id'] as String,
        title: section['title'] as String,
        items: items,
      );
    }).toList();
  }

  void setToggle(String id, bool value) => _toggles[id] = value;

  bool getToggle(String id) => _toggles[id] ?? false;
}
