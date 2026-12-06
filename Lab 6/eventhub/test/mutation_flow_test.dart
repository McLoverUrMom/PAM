import 'package:eventhub/data/event_repository.dart';
import 'package:eventhub/data/mock_event_repository.dart';
import 'package:eventhub/data/mock_ticket_repository.dart';
import 'package:eventhub/data/ticket_repository.dart';
import 'package:eventhub/models/events_model.dart';
import 'package:eventhub/models/tickets_model.dart';
import 'package:eventhub/router.dart';
import 'package:eventhub/screens/event_details_screen.dart';
import 'package:eventhub/screens/home_screen.dart';
import 'package:eventhub/screens/profile_screen.dart';
import 'package:eventhub/screens/purchase_screen.dart';
import 'package:eventhub/screens/tickets_screen.dart';
import 'package:eventhub/widgets/event_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'mock_app.dart';

void main() {
  setUp(() => router.go('/login'));

  testWidgets('event add, rename and delete stay in sync across screens', (
    tester,
  ) async {
    await tester.pumpWidget(mockApp());
    router.go('/events');
    await tester.pumpAndSettle();
    final model = tester.element(find.byType(HomeScreen)).read<EventsModel>();

    await tester.tap(find.text('Добавить событие'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Новый митап');
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();
    final id = model.events.last.id;
    expect(model.byId(id)?.title, 'Новый митап');

    router.go('/events/$id');
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Изменить название'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Изменить название'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).last,
      'Обновлённый митап',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    expect(model.byId(id)?.title, 'Обновлённый митап');
    ScaffoldMessenger.of(tester.element(find.byType(EventDetailsScreen)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Удалить событие'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить событие'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Удалить'));
    await tester.pumpAndSettle();
    expect(model.byId(id), isNull);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('ticket deletion needs confirmation and updates the list', (
    tester,
  ) async {
    await tester.pumpWidget(mockApp());
    router.go('/tickets');
    await tester.pumpAndSettle();
    final model = tester
        .element(find.byType(TicketsScreen))
        .read<TicketsModel>();
    expect(model.tickets, hasLength(2));

    await tester.tap(find.byTooltip('Удалить билет №101'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(model.tickets, hasLength(2));

    await tester.tap(find.byTooltip('Удалить билет №101'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Удалить'));
    await tester.pumpAndSettle();
    expect(model.tickets, hasLength(1));
    expect(find.byTooltip('Удалить билет №101'), findsNothing);
  });

  testWidgets('failed purchase keeps the form open and can be retried', (
    tester,
  ) async {
    await tester.pumpWidget(mockApp());
    router.go('/tickets');
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(TicketsScreen));
    final tickets = context.read<TicketsModel>();
    final repository = context.read<TicketRepository>() as MockTicketRepository;

    router.go('/events/1/buy');
    await tester.pumpAndSettle();
    repository.simulateError = true;
    await tester.enterText(find.byType(TextFormField), '2');
    await tester.tap(find.text('Подтвердить заказ'));
    await tester.pumpAndSettle();
    expect(find.byType(PurchaseScreen), findsOneWidget);
    expect(find.textContaining('Сервер не отвечает'), findsOneWidget);
    expect(tickets.tickets, hasLength(2));

    repository.simulateError = false;
    await tester.tap(find.text('Подтвердить заказ'));
    await tester.pumpAndSettle();
    expect(tickets.tickets, hasLength(3));
    expect(tickets.tickets.last.quantity, 2);
  });

  testWidgets('profile switch makes refresh fail and retry recover', (
    tester,
  ) async {
    await tester.pumpWidget(mockApp());
    router.go('/profile');
    await tester.pumpAndSettle();
    final profileContext = tester.element(find.byType(ProfileScreen));
    final eventRepository =
        profileContext.read<EventRepository>() as MockEventRepository;
    final ticketRepository =
        profileContext.read<TicketRepository>() as MockTicketRepository;

    await tester.tap(find.text('Симулировать сбой сети'));
    await tester.pump();
    expect(eventRepository.simulateError, isTrue);
    expect(ticketRepository.simulateError, isTrue);

    router.go('/events');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Обновить афишу'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Сервер не отвечает — повторите попытку'), findsOneWidget);

    await tester.tap(find.text('Повторить'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Сервер не отвечает — повторите попытку'), findsOneWidget);

    router.go('/profile');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Симулировать сбой сети'));
    await tester.pump();
    expect(eventRepository.simulateError, isFalse);
    expect(ticketRepository.simulateError, isFalse);

    router.go('/events');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.byType(EventCard), findsWidgets);
  });
}
