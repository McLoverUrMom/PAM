import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventhub/data/mock_data.dart';
import 'package:eventhub/main.dart';
import 'package:eventhub/screens/event_details_screen.dart';
import 'package:eventhub/screens/auth_screen.dart';
import 'package:eventhub/screens/tickets_screen.dart';
import 'package:eventhub/widgets/event_card.dart';
import 'package:eventhub/widgets/event_info_tile.dart';
import 'package:eventhub/widgets/ticket_card.dart';

void main() {
  testWidgets('EventHub opens its start screen', (tester) async {
    await tester.pumpWidget(const EventHubApp());

    expect(find.text('EventHub'), findsOneWidget);
    expect(find.text('Местные события в одном месте'), findsOneWidget);
    expect(mockEvents, hasLength(8));
    expect(find.byType(EventCard), findsWidgets);

    final context = tester.element(find.text('EventHub'));
    final theme = Theme.of(context);
    expect(theme.useMaterial3, isTrue);
    expect(
      theme.colorScheme.primary,
      ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)).primary,
    );
  });

  testWidgets('category filter shows only matching events', (tester) async {
    await tester.pumpWidget(const EventHubApp());
    await tester.tap(find.text('Спорт'));
    await tester.pump();

    expect(find.byType(EventCard), findsOneWidget);
    expect(find.text('Городской забег'), findsOneWidget);
    expect(find.text('Вечер живой музыки'), findsNothing);
  });

  testWidgets('navigation opens tickets, profile and selected event details', (
    tester,
  ) async {
    await tester.pumpWidget(const EventHubApp());

    await tester.tap(find.text('Билеты'));
    await tester.pumpAndSettle();
    expect(find.byType(TicketsScreen), findsOneWidget);
    expect(find.text('Мои билеты'), findsOneWidget);

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);

    await tester.tap(find.text('Афиша'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EventCard).first);
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsOneWidget);
    expect(find.text('Вечер живой музыки'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsNothing);
    expect(find.byType(EventCard), findsWidgets);
  });

  testWidgets('detail and tickets screens render mock data', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: EventDetailsScreen(event: mockEvents.first)),
    );
    expect(find.text('Вечер живой музыки'), findsOneWidget);
    expect(find.text('Описание'), findsOneWidget);
    expect(find.byType(EventInfoTile), findsNWidgets(3));

    await tester.pumpWidget(const MaterialApp(home: TicketsScreen()));
    expect(find.text('Мои билеты'), findsOneWidget);
    expect(find.text('360 MDL'), findsOneWidget);
    expect(find.byType(TicketCard), findsNWidgets(2));
  });

  testWidgets('detail widgets use the selected event data', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: EventDetailsScreen(event: mockEvents[3])),
    );

    expect(find.text('Фестиваль уличной еды'), findsOneWidget);
    expect(
      find.text('Площадь Великого Национального Собрания'),
      findsOneWidget,
    );
    expect(find.text('Бесплатно'), findsOneWidget);
  });

  testWidgets('auth form validates input and stays in demo mode', (
    tester,
  ) async {
    await tester.pumpWidget(const EventHubApp());
    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await tester.pump();
    expect(find.text('Введите адрес электронной почты'), findsOneWidget);
    expect(find.text('Введите пароль'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await tester.pump();
    expect(find.text('Демо: вход пока не подключён'), findsOneWidget);

    await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
    await tester.pump();
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.text('Создайте аккаунт'), findsOneWidget);
  });
}
