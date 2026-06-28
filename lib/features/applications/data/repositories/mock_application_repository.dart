import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/applications/domain/entities/application.dart';

class MockApplicationRepository {
  MockApplicationRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;
  List<VolunteerApplication>? _apps;

  Future<List<VolunteerApplication>> _load() async {
    if (_apps != null) return _apps!;
    final json = await _dataSource.loadJson(AssetPaths.applications);
    _apps = (json['applications'] as List<dynamic>)
        .map(
          (e) => VolunteerApplication(
            id: e['id'] as String,
            eventId: e['eventId'] as String,
            eventTitle: e['eventTitle'] as String,
            imageUrl: e['imageUrl'] as String,
            status: e['status'] as String,
            location: e['location'] as String,
            dateLabel: e['dateLabel'] as String,
            role: e['role'] as String,
            appliedDate: e['appliedDate'] as String,
            hasPass: e['hasPass'] as bool? ?? false,
            hasFeedback: e['hasFeedback'] as bool? ?? false,
            feedback: e['feedback'] as String?,
          ),
        )
        .toList();
    return _apps!;
  }

  Future<VolunteerApplication?> getById(String id) async {
    final all = await _load();
    try {
      return all.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<VolunteerApplication>> getAll({String? statusFilter}) async {
    final all = await _load();
    if (statusFilter == null || statusFilter == 'All') return all;
    return all
        .where((a) => a.status.toLowerCase() == statusFilter.toLowerCase())
        .toList();
  }

  Future<void> submitApplication({
    required String eventId,
    required String eventTitle,
    required String role,
    required String imageUrl,
    required String location,
    required String dateLabel,
  }) async {
    final all = await _load();
    _apps = [
      VolunteerApplication(
        id: 'app-${all.length + 1}',
        eventId: eventId,
        eventTitle: eventTitle,
        imageUrl: imageUrl,
        status: 'pending',
        location: location,
        dateLabel: dateLabel,
        role: role,
        appliedDate: 'Today',
        hasPass: false,
        hasFeedback: false,
        feedback: null,
      ),
      ...all,
    ];
  }
}
