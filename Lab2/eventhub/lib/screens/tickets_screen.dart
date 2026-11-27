import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';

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
        itemBuilder: (context, index) {
          final ticket = mockTickets[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.confirmation_number_outlined),
              title: Text(ticket.event.title),
              subtitle: Text(
                '${ticket.event.dateLabel}\n${ticket.quantity} билета · №${ticket.id}',
              ),
              isThreeLine: true,
              trailing: Text('${ticket.totalPrice} MDL'),
            ),
          );
        },
      ),
    );
  }
}
