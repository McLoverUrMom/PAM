import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../widgets/event_info_tile.dart';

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
                EventInfoTile(
                  icon: Icons.calendar_today,
                  label: 'Дата и время',
                  value: event.dateLabel,
                ),
                EventInfoTile(
                  icon: Icons.location_on_outlined,
                  label: 'Место',
                  value: event.venue,
                ),
                EventInfoTile(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Вход',
                  value: event.price == 0 ? 'Бесплатно' : '${event.price} MDL',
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
