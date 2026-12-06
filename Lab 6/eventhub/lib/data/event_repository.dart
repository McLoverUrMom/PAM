import 'event.dart';
import 'page_result.dart';
import 'result.dart';

abstract interface class EventRepository {
  Future<Result<List<Event>>> getAll();
  Future<Result<PageResult<Event>>> getPage({
    required int page,
    required int limit,
    String search = '',
  });
  Future<Result<Event>> getById(int id);
  Future<Result<Event>> create(Event event);
  Future<Result<Event>> update(Event event);
  Future<Result<bool>> delete(int id);
}
