import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/organizer/domain/entities/organizer_dashboard.dart';

class MockOrganizerRepository {
  MockOrganizerRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;

  Future<OrganizerDashboard> getDashboard() async {
    final json = await _dataSource.loadJson(AssetPaths.organizer);
    final dash = json['dashboard'] as Map<String, dynamic>;
    final stats = dash['stats'] as Map<String, dynamic>;
    return OrganizerDashboard(
      greeting: dash['greeting'] as String,
      pendingApplicationsText: dash['pendingApplicationsText'] as String,
      stats: DashboardStats(
        activeEvents: stats['activeEvents'] as int,
        totalVolunteers: stats['totalVolunteers'] as int,
        pendingApps: stats['pendingApps'] as int,
        attendees: stats['attendees'] as int,
      ),
      myEvents: (json['myEvents'] as List<dynamic>)
          .map(
            (e) => OrganizerEvent(
              id: e['id'] as String,
              title: e['title'] as String,
              status: e['status'] as String,
              dateLabel: e['dateLabel'] as String,
              location: e['location'] as String,
              imageUrl: e['imageUrl'] as String,
              volunteerCount: e['volunteerCount'] as int,
              attendeeCount: e['attendeeCount'] as int,
              applicationCount: e['applicationCount'] as int,
              hasPendingApps: e['hasPendingApps'] as bool? ?? false,
            ),
          )
          .toList(),
    );
  }
}
