import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/onboarding/domain/entities/onboarding_data.dart';

class MockOnboardingRepository {
  MockOnboardingRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;

  Future<OnboardingData> load() async {
    final json = await _dataSource.loadJson(AssetPaths.onboarding);
    final step2 = json['step2'] as Map<String, dynamic>;
    final profile = json['profileStep'] as Map<String, dynamic>;
    return OnboardingData(
      roles: (json['roles'] as List<dynamic>)
          .map(
            (e) => RoleOption(
              id: e['id'] as String,
              title: e['title'] as String,
              description: e['description'] as String,
              icon: e['icon'] as String,
            ),
          )
          .toList(),
      interests: (json['interests'] as List<dynamic>).cast<String>(),
      step2Title: step2['title'] as String,
      step2Subtitle: step2['subtitle'] as String,
      profileTitle: profile['title'] as String,
      profileSubtitle: profile['subtitle'] as String,
    );
  }
}
