import 'http_crud_repository.dart';
import 'result.dart';
import 'ticket.dart';
import 'ticket_repository.dart';

class HttpTicketRepository extends HttpCrudRepository<Ticket>
    implements TicketRepository {
  HttpTicketRepository({
    required super.baseUrl,
    required super.tokens,
    super.client,
  }) : super(
         path: '/tickets',
         fromJson: _ticketFromJson,
         toJson: _ticketToJson,
       );

  @override
  Future<Result<Ticket>> update(Ticket ticket) => updateById(ticket, ticket.id);
}

Ticket _ticketFromJson(Map<String, dynamic> json) => Ticket(
  id: json['id'] as int,
  eventId: json['eventId'] as int,
  quantity: json['quantity'] as int,
  eventTitle: json['eventTitle'] as String?,
  eventDateLabel: json['eventDateLabel'] as String?,
  eventPrice: json['eventPrice'] as int?,
);

Map<String, Object?> _ticketToJson(Ticket ticket) => {
  'eventId': ticket.eventId,
  'quantity': ticket.quantity,
};
