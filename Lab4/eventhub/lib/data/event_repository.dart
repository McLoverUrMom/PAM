import 'event.dart';
import 'result.dart';

abstract interface class EventRepository {
  Future<Result<List<Event>>> getAll();
  Future<Result<Event>> getById(int id);
  Future<Result<Event>> create(Event event);
  Future<Result<Event>> update(Event event);
  Future<Result<bool>> delete(int id);
}
