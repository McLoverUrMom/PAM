import 'package:eventhub/data/ticket.dart';
import 'package:eventhub/widgets/ticket_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'ticket shows server event data outside the current events page',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TicketCard(
              ticket: const Ticket(
                id: 7,
                eventId: 31,
                quantity: 2,
                eventTitle: 'Вечер живой музыки',
                eventDateLabel: '15.03.2027',
                eventPrice: 150,
              ),
              event: null,
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Вечер живой музыки'), findsOneWidget);
      expect(find.textContaining('15.03.2027'), findsOneWidget);
      expect(find.text('300 MDL'), findsOneWidget);
      expect(find.text('Событие недоступно'), findsNothing);
    },
  );
}
