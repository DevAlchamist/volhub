import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/config/domain/entities/app_config.dart';

class MockConfigRepository {
  MockConfigRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;
  AppConfig? _cache;

  Future<AppConfig> getConfig() async {
    if (_cache != null) return _cache!;
    final json = await _dataSource.loadJson(AssetPaths.appConfig);
    final welcome = json['welcome'] as Map<String, dynamic>;
    final login = json['login'] as Map<String, dynamic>;
    final signUp = json['signUp'] as Map<String, dynamic>;
    final forgotPassword = json['forgotPassword'] as Map<String, dynamic>;
    _cache = AppConfig(
      appName: json['appName'] as String,
      tagline: json['tagline'] as String,
      welcome: WelcomeConfig(
        heroTitle: welcome['heroTitle'] as String,
        heroSubtitle: welcome['heroSubtitle'] as String,
        getStartedLabel: welcome['getStartedLabel'] as String,
        loginLabel: welcome['loginLabel'] as String,
        guestLabel: welcome['guestLabel'] as String,
      ),
      login: LoginConfig(
        title: login['title'] as String,
        subtitle: login['subtitle'] as String,
      ),
      signUp: LoginConfig(
        title: signUp['title'] as String,
        subtitle: signUp['subtitle'] as String,
      ),
      forgotPassword: LoginConfig(
        title: forgotPassword['title'] as String,
        subtitle: forgotPassword['subtitle'] as String,
      ),
    );
    return _cache!;
  }
}
