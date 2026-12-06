import 'mock_data.dart';
import 'page_result.dart';
import 'result.dart';
import 'ticket_repository.dart';

class MockTicketRepository implements TicketRepository {
  MockTicketRepository({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;
  final List<Ticket> _tickets = List.of(mockTickets);
  bool simulateError = false;
  int _nextId = mockTickets.last.id + 1;

  Future<Result<T>> _respond<T>(Result<T> Function() action) async {
    await Future<void>.delayed(delay);
    if (simulateError) return Err<T>('Сервер не отвечает — повторите попытку');
    return action();
  }

  @override
  Future<Result<List<Ticket>>> getAll() =>
      _respond(() => Ok<List<Ticket>>(List.unmodifiable(_tickets)));

  @override
  Future<Result<PageResult<Ticket>>> getPage({
    required int page,
    required int limit,
    String search = '',
  }) => _respond(() {
    final matches = _tickets
        .where((ticket) => ticket.eventId.toString().contains(search))
        .toList();
    final start = (page - 1) * limit;
    return Ok(
      PageResult<Ticket>(
        items: List.unmodifiable(
          start >= matches.length
              ? <Ticket>[]
              : matches.skip(start).take(limit),
        ),
        page: page,
        limit: limit,
        total: matches.length,
      ),
    );
  });

  @override
  Future<Result<Ticket>> getById(int id) => _respond(() {
    for (final ticket in _tickets) {
      if (ticket.id == id) return Ok(ticket);
    }
    return const Err('Билет не найден');
  });

  @override
  Future<Result<Ticket>> create(Ticket ticket) => _respond(() {
    final created = ticket.copyWith(id: _nextId++);
    _tickets.add(created);
    return Ok(created);
  });

  @override
  Future<Result<Ticket>> update(Ticket ticket) => _respond(() {
    final index = _tickets.indexWhere((item) => item.id == ticket.id);
    if (index < 0) return const Err('Билет не найден');
    _tickets[index] = ticket;
    return Ok(ticket);
  });

  @override
  Future<Result<bool>> delete(int id) => _respond(() {
    final before = _tickets.length;
    _tickets.removeWhere((ticket) => ticket.id == id);
    return Ok(_tickets.length < before);
  });
}
