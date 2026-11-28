import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';

/// Экран покупки для события из адреса; форма будет добавлена в задании 5.
class PurchaseScreen extends StatelessWidget {
  const PurchaseScreen({super.key, required this.eventId});

  final int eventId;

  @override
  Widget build(BuildContext context) {
    final matches = mockEvents.where((event) => event.id == eventId);
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Событие не найдено')),
        body: const Center(child: Text('Проверьте адрес события')),
      );
    }
    final event = matches.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Покупка билета')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(event.venue),
            Text(event.dateLabel),
            const SizedBox(height: 12),
            Text(event.price == 0 ? 'Бесплатно' : '${event.price} MDL'),
            const SizedBox(height: 24),
            const Text('Покупка билетов пока недоступна.'),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.go('/tickets'),
              icon: const Icon(Icons.confirmation_number_outlined),
              label: const Text('Посмотреть мои билеты'),
            ),
          ],
        ),
      ),
    );
  }
}
