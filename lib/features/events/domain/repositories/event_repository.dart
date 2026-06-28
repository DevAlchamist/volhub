import 'package:volhub/features/events/domain/entities/event.dart';

abstract class EventRepository {
  Future<List<Event>> getFeatured();
  Future<List<Event>> getNearby();
  Future<List<Event>> getAll();
  Future<List<Event>> explore({
    List<String> filters = const [],
    String sort = 'relevance',
  });
  Future<Event?> getById(String id);
  Future<List<Event>> getSaved();
  Future<void> toggleSaved(String id);
}
