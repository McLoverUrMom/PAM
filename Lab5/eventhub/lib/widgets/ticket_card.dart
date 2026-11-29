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
    return Card(
      child: Row(
        children: [
          Expanded(
            child: ListTile(
              leading: const Icon(Icons.confirmation_number_outlined),
              title: Text(event?.title ?? 'Событие недоступно'),
              subtitle: Text(
                '${event?.dateLabel ?? 'Дата недоступна'}\n${ticket.quantity} билета · №${ticket.id}',
              ),
              isThreeLine: true,
              trailing: Text(
                event == null ? '—' : '${event!.price * ticket.quantity} MDL',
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
