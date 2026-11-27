import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventhub/data/mock_data.dart';
import 'package:eventhub/main.dart';
import 'package:eventhub/screens/event_details_screen.dart';
import 'package:eventhub/screens/tickets_screen.dart';
import 'package:eventhub/widgets/event_card.dart';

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

  testWidgets('detail and tickets screens render mock data', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: EventDetailsScreen(event: mockEvents.first)),
    );
    expect(find.text('Вечер живой музыки'), findsOneWidget);
    expect(find.text('Описание'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: TicketsScreen()));
    expect(find.text('Мои билеты'), findsOneWidget);
    expect(find.text('360 MDL'), findsOneWidget);
  });
}
