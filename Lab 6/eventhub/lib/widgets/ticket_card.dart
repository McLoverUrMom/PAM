import 'package:material_ui/material_ui.dart';

import '../data/event.dart';
import '../data/ticket.dart';

/// Карточка одного билета с данными связанного события.
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.ticket,
    required this.event,
    required this.onDelete,
  });

  final Ticket ticket;
  final Event? event;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final title = event?.title ?? ticket.eventTitle ?? 'Событие недоступно';
    final dateLabel =
        event?.dateLabel ?? ticket.eventDateLabel ?? 'Дата недоступна';
    final price = event?.price ?? ticket.eventPrice;
    return Card(
      child: Row(
        children: [
          Expanded(
            child: ListTile(
              leading: const Icon(Icons.confirmation_number_outlined),
              title: Text(title),
              subtitle: Text(
                '$dateLabel\n${ticket.quantity} билета · №${ticket.id}',
              ),
              isThreeLine: true,
              trailing: Text(
                price == null ? '—' : '${price * ticket.quantity} MDL',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Удалить билет №${ticket.id}',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
