import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';

/// Статический экран с подробной информацией о выбранном событии.
class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('О событии')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              Icons.event,
              size: 72,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(event.category, style: TextStyle(color: colors.primary)),
          const SizedBox(height: 8),
          Text(event.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Дата и время'),
                  subtitle: Text(event.dateLabel),
                ),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Место'),
                  subtitle: Text(event.venue),
                ),
                ListTile(
                  leading: const Icon(Icons.confirmation_number_outlined),
                  title: const Text('Вход'),
                  subtitle: Text(
                    event.price == 0 ? 'Бесплатно' : '${event.price} MDL',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Описание', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(event.description),
        ],
      ),
    );
  }
}
