import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../widgets/ticket_card.dart';

/// Статический список демонстрационных билетов пользователя.
class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мои билеты')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: mockTickets.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => TicketCard(
          ticket: mockTickets[index],
          event: mockEvents.firstWhere(
            (event) => event.id == mockTickets[index].eventId,
          ),
        ),
      ),
    );
  }
}
