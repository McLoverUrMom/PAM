import 'result.dart';
import 'page_result.dart';
import 'ticket.dart';

abstract interface class TicketRepository {
  Future<Result<List<Ticket>>> getAll();
  Future<Result<PageResult<Ticket>>> getPage({
    required int page,
    required int limit,
    String search = '',
  });
  Future<Result<Ticket>> getById(int id);
  Future<Result<Ticket>> create(Ticket ticket);
  Future<Result<Ticket>> update(Ticket ticket);
  Future<Result<bool>> delete(int id);
}
