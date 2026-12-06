import 'package:eventhub/data/mock_event_repository.dart';
import 'package:eventhub/data/mock_ticket_repository.dart';
import 'package:eventhub/models/events_model.dart';
import 'package:eventhub/models/tickets_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('event mutations update subscribers without reloading', () async {
    final repository = MockEventRepository(delay: Duration.zero);
    final model = EventsModel(repository);
    addTearDown(model.dispose);
    await model.load();
    var notifications = 0;
    model.addListener(() => notifications++);

    expect(await model.add(model.events.first), isNull);
    final added = model.events.last;
    expect(model.events, hasLength(9));
    expect(notifications, 1);

    expect(await model.update(added.copyWith(title: 'Новое название')), isNull);
    expect(model.byId(added.id)?.title, 'Новое название');
    expect(notifications, 2);

    repository.simulateError = true;
    expect(await model.delete(added.id), isNotNull);
    expect(model.byId(added.id), isNotNull);
    expect(notifications, 2);
    repository.simulateError = false;

    expect(await model.delete(added.id), isNull);
    expect(model.byId(added.id), isNull);
    expect(notifications, 3);
  });

  test('ticket deletion updates the shared list', () async {
    final repository = MockTicketRepository(delay: Duration.zero);
    final model = TicketsModel(repository);
    addTearDown(model.dispose);
    await model.load();
    expect(await model.delete(101), isNull);
    expect(model.tickets.map((ticket) => ticket.id), isNot(contains(101)));
  });
}
