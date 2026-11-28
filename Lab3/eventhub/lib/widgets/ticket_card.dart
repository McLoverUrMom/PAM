import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';

/// Карточка одного билета с данными связанного события.
class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.confirmation_number_outlined),
        title: Text(ticket.event.title),
        subtitle: Text(
          '${ticket.event.dateLabel}\n${ticket.quantity} билета · №${ticket.id}',
        ),
        isThreeLine: true,
        trailing: Text(
          '${ticket.totalPrice} MDL',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
