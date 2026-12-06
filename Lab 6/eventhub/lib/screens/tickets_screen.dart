import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/events_model.dart';
import '../models/tickets_model.dart';
import '../widgets/ticket_card.dart';
import '../widgets/load_error_view.dart';
import '../widgets/page_controls.dart';
import '../widgets/search_box.dart';

/// Билеты и связанные события поступают через модели.
class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  Future<void> _deleteTicket(BuildContext context, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить билет?'),
        content: Text('Билет №$id будет удалён из списка.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = await context.read<TicketsModel>().delete(id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? 'Билет удалён')));
  }

  @override
  Widget build(BuildContext context) {
    final ticketsModel = context.watch<TicketsModel>();
    final eventsModel = context.watch<EventsModel>();
    if (ticketsModel.isLoading || eventsModel.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final error = ticketsModel.error ?? eventsModel.error;
    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Мои билеты')),
        body: LoadErrorView(
          message: error,
          onRetry: () {
            if (ticketsModel.error != null) context.read<TicketsModel>().load();
            if (eventsModel.error != null) context.read<EventsModel>().load();
          },
        ),
      );
    }
    final tickets = ticketsModel.tickets;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои билеты'),
        actions: [
          IconButton(
            tooltip: 'Обновить билеты',
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<TicketsModel>().load(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBox(
              label: 'Поиск по номеру события',
              query: ticketsModel.search,
              onSearch: ticketsModel.searchFor,
            ),
          ),
          Expanded(
            child: tickets.isEmpty
                ? const Center(child: Text('Билеты не найдены'))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: tickets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => TicketCard(
                      key: ValueKey(tickets[index].id),
                      ticket: tickets[index],
                      event: eventsModel.byId(tickets[index].eventId),
                      onDelete: () => _deleteTicket(context, tickets[index].id),
                    ),
                  ),
          ),
          PageControls(
            page: ticketsModel.page,
            pageCount: ticketsModel.pageCount,
            total: ticketsModel.total,
            onPrevious: ticketsModel.page > 1
                ? ticketsModel.previousPage
                : null,
            onNext: ticketsModel.page < ticketsModel.pageCount
                ? ticketsModel.nextPage
                : null,
          ),
        ],
      ),
    );
  }
}
