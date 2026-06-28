import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/events/data/models/event_dto.dart';
import 'package:volhub/features/events/domain/entities/event.dart';
import 'package:volhub/features/events/domain/repositories/event_repository.dart';

class MockEventRepository implements EventRepository {
  MockEventRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;
  List<Event>? _cache;

  Future<List<Event>> _loadAll() async {
    if (_cache != null) return _cache!;
    final json = await _dataSource.loadJson(AssetPaths.events);
    final list = (json['events'] as List<dynamic>)
        .map((e) => EventDto.fromJson(e as Map<String, dynamic>).toEntity())
        .toList();
    _cache = list;
    return list;
  }

  @override
  Future<List<Event>> getFeatured() async {
    final all = await _loadAll();
    return all.where((e) => e.isFeatured).toList();
  }

  @override
  Future<List<Event>> getNearby() async {
    final all = await _loadAll();
    return all.where((e) => e.isNearby).toList();
  }

  @override
  Future<List<Event>> getAll() => _loadAll();

  @override
  Future<List<Event>> explore({
    List<String> filters = const [],
    String sort = 'relevance',
  }) async {
    var all = await _loadAll();
    if (filters.isNotEmpty) {
      all = all
          .where(
            (e) => filters.any(
              (f) =>
                  e.category.toLowerCase().contains(f.toLowerCase()) ||
                  e.categoryId == f.toLowerCase(),
            ),
          )
          .toList();
    }
    if (sort == 'date') {
      all = List.from(all);
    }
    return all;
  }

  @override
  Future<Event?> getById(String id) async {
    final all = await _loadAll();
    try {
      return all.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Event>> getSaved() async {
    final all = await _loadAll();
    return all.where((e) => e.isSaved).toList();
  }

  @override
  Future<void> toggleSaved(String id) async {
    final all = await _loadAll();
    _cache = all
        .map(
          (e) => e.id == id
              ? Event(
                  id: e.id,
                  title: e.title,
                  category: e.category,
                  categoryId: e.categoryId,
                  location: e.location,
                  dateLabel: e.dateLabel,
                  shortDate: e.shortDate,
                  time: e.time,
                  imageUrl: e.imageUrl,
                  isFree: e.isFree,
                  isFeatured: e.isFeatured,
                  isNearby: e.isNearby,
                  isSaved: !e.isSaved,
                  distanceKm: e.distanceKm,
                  organizerId: e.organizerId,
                  organizerName: e.organizerName,
                  attendeeCount: e.attendeeCount,
                  description: e.description,
                  volunteerRoles: e.volunteerRoles,
                )
              : e,
        )
        .toList();
  }
}
