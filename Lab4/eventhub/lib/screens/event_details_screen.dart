import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/saved_events_model.dart';
import '../widgets/event_info_tile.dart';

/// Экран подробностей находит событие по id из адреса.
class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    final matches = mockEvents.where((event) => event.id == id);
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Событие не найдено')),
        body: const Center(child: Text('Проверьте адрес события')),
      );
    }
    final event = matches.first;
    final colors = Theme.of(context).colorScheme;
    final isSaved = context.watch<SavedEventsModel>().contains(id);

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
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.push('/events/$id/buy'),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Купить билет'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              final savedEvents = context.read<SavedEventsModel>();
              if (isSaved) {
                savedEvents.remove(id);
              } else {
                savedEvents.save(id);
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isSaved
                        ? '«${event.title}» удалено из сохранённого'
                        : '«${event.title}» сохранено',
                  ),
                ),
              );
            },
            icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_outline),
            label: Text(
              isSaved ? 'Убрать из сохранённого' : 'Сохранить событие',
            ),
          ),
        ],
      ),
    );
  }
}
