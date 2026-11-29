import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/events_model.dart';
import '../models/tickets_model.dart';
import '../widgets/ticket_card.dart';
import '../widgets/load_error_view.dart';

/// Билеты и связанные события поступают через модели.
class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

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
      appBar: AppBar(title: const Text('Мои билеты')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: tickets.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => TicketCard(
          key: ValueKey(tickets[index].id),
          ticket: tickets[index],
          event: eventsModel.byId(tickets[index].eventId),
        ),
      ),
    );
  }
}
