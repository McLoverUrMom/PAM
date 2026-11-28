import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';

/// Краткое представление события в афише.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, this.onTap});

  final Event event;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: Icon(_iconForCategory(event.category)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text('${event.dateLabel} · ${event.venue}'),
                    const SizedBox(height: 4),
                    Text(
                      event.price == 0 ? 'Бесплатно' : '${event.price} MDL',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForCategory(String category) => switch (category) {
    'Музыка' => Icons.music_note,
    'Спорт' => Icons.directions_run,
    'Искусство' => Icons.palette,
    'Еда' => Icons.restaurant,
    'Кино' => Icons.movie,
    _ => Icons.school,
  };
}
