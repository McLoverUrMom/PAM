import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../widgets/ticket_card.dart';

/// Статический список демонстрационных билетов пользователя.
class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои билеты'),
        actions: [
          IconButton(
            tooltip: 'Афиша',
            icon: const Icon(Icons.event_outlined),
            onPressed: () => context.go('/events'),
          ),
          IconButton(
            tooltip: 'Профиль',
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: mockTickets.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => TicketCard(ticket: mockTickets[index]),
      ),
    );
  }
}
