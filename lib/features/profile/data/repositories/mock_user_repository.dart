import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/profile/domain/entities/user_profile.dart';

class MockUserRepository {
  MockUserRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;
  UserProfile? _profile;

  Future<UserProfile> getCurrentUser() async {
    if (_profile != null) return _profile!;
    final json = await _dataSource.loadJson(AssetPaths.users);
    final u = json['currentUser'] as Map<String, dynamic>;
    final stats = u['stats'] as Map<String, dynamic>;
    _profile = UserProfile(
      id: u['id'] as String,
      name: u['name'] as String,
      email: u['email'] as String,
      role: u['role'] as String,
      location: u['location'] as String,
      bio: u['bio'] as String,
      avatarUrl: u['avatarUrl'] as String,
      interests: (u['interests'] as List<dynamic>).cast<String>(),
      stats: UserStats(
        eventsAttended: stats['eventsAttended'] as int,
        hoursVolunteered: stats['hoursVolunteered'] as int,
        applicationsCount: stats['applicationsCount'] as int,
      ),
    );
    return _profile!;
  }

  Future<void> updateProfile({
    String? name,
    String? location,
    String? bio,
    List<String>? interests,
  }) async {
    final current = await getCurrentUser();
    _profile = UserProfile(
      id: current.id,
      name: name ?? current.name,
      email: current.email,
      role: current.role,
      location: location ?? current.location,
      bio: bio ?? current.bio,
      avatarUrl: current.avatarUrl,
      interests: interests ?? current.interests,
      stats: current.stats,
    );
  }

  Future<List<ProfileActivity>> getActivities() async {
    final json = await _dataSource.loadJson(AssetPaths.profileActivities);
    return (json['activities'] as List<dynamic>)
        .map(
          (e) => ProfileActivity(
            id: e['id'] as String,
            title: e['title'] as String,
            dateLabel: e['dateLabel'] as String,
            status: e['status'] as String,
            icon: e['icon'] as String,
          ),
        )
        .toList();
  }
}
