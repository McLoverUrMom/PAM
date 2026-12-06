import 'event_repository.dart';
import 'mock_data.dart';
import 'page_result.dart';
import 'result.dart';

class MockEventRepository implements EventRepository {
  MockEventRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;
  final List<Event> _events = List.of(mockEvents);
  bool simulateError = false;
  int _nextId = mockEvents.last.id + 1;

  Future<Result<T>> _respond<T>(Result<T> Function() action) async {
    await Future<void>.delayed(delay);
    if (simulateError) return Err<T>('Сервер не отвечает — повторите попытку');
    return action();
  }

  @override
  Future<Result<List<Event>>> getAll() =>
      _respond(() => Ok<List<Event>>(List.unmodifiable(_events)));

  @override
  Future<Result<PageResult<Event>>> getPage({
    required int page,
    required int limit,
    String search = '',
  }) => _respond(() {
    final query = search.toLowerCase();
    final matches = _events
        .where(
          (event) =>
              event.title.toLowerCase().contains(query) ||
              event.category.toLowerCase().contains(query) ||
              event.venue.toLowerCase().contains(query),
        )
        .toList();
    final start = (page - 1) * limit;
    return Ok(
      PageResult<Event>(
        items: List.unmodifiable(
          start >= matches.length ? <Event>[] : matches.skip(start).take(limit),
        ),
        page: page,
        limit: limit,
        total: matches.length,
      ),
    );
  });

  @override
  Future<Result<Event>> getById(int id) => _respond(() {
    for (final event in _events) {
      if (event.id == id) return Ok(event);
    }
    return const Err('Событие не найдено');
  });

  @override
  Future<Result<Event>> create(Event event) => _respond(() {
    final created = event.copyWith(id: _nextId++);
    _events.add(created);
    return Ok(created);
  });

  @override
  Future<Result<Event>> update(Event event) => _respond(() {
    final index = _events.indexWhere((item) => item.id == event.id);
    if (index < 0) return const Err('Событие не найдено');
    _events[index] = event;
    return Ok(event);
  });

  @override
  Future<Result<bool>> delete(int id) => _respond(() {
    final before = _events.length;
    _events.removeWhere((event) => event.id == id);
    return Ok(_events.length < before);
  });
}
