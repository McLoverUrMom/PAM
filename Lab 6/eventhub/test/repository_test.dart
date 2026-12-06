import 'package:eventhub/data/event.dart';
import 'package:eventhub/data/mock_event_repository.dart';
import 'package:eventhub/data/mock_ticket_repository.dart';
import 'package:eventhub/data/result.dart';
import 'package:eventhub/data/ticket.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('event repository supports CRUD and a switchable failure', () async {
    final repository = MockEventRepository(delay: Duration.zero);
    final initial = (await repository.getAll() as Ok<List<Event>>).value;
    expect(initial, hasLength(8));
    expect(() => initial.add(initial.first), throwsUnsupportedError);

    final created = (await repository.create(initial.first) as Ok<Event>).value;
    expect(created.id, isNot(initial.first.id));
    expect(
      (await repository.getById(created.id) as Ok<Event>).value.id,
      created.id,
    );
    expect(await repository.update(created), isA<Ok<Event>>());
    expect((await repository.delete(created.id) as Ok<bool>).value, isTrue);
    expect(await repository.getById(created.id), isA<Err<Event>>());

    repository.simulateError = true;
    expect(await repository.getAll(), isA<Err<List<Event>>>());
    repository.simulateError = false;
    expect(await repository.getAll(), isA<Ok<List<Event>>>());
  });

  test('ticket repository has independent in-memory CRUD', () async {
    final repository = MockTicketRepository(delay: Duration.zero);
    final tickets = (await repository.getAll() as Ok<List<Ticket>>).value;
    expect(tickets, hasLength(2));
    final created =
        (await repository.create(tickets.first) as Ok<Ticket>).value;
    expect(created.id, isNot(tickets.first.id));
    expect(await repository.update(created), isA<Ok<Ticket>>());
    expect((await repository.delete(created.id) as Ok<bool>).value, isTrue);
    repository.simulateError = true;
    expect(await repository.getAll(), isA<Err<List<Ticket>>>());
  });
}
