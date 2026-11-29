import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/event.dart';
import '../models/events_model.dart';
import '../models/saved_events_model.dart';
import '../widgets/event_info_tile.dart';
import '../widgets/load_error_view.dart';

/// Экран подробностей находит событие по id в модели.
class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.id});

  final int id;

  Future<void> _rename(BuildContext context, Event event) async {
    var draftTitle = event.title;
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Изменить название'),
        content: TextFormField(
          initialValue: event.title,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Название'),
          onChanged: (value) => draftTitle = value.trim(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              final value = draftTitle;
              if (value.isNotEmpty) Navigator.pop(dialogContext, value);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (!context.mounted || title == null || title == event.title) return;
    final error = await context.read<EventsModel>().update(
      event.copyWith(title: title),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? 'Событие обновлено')));
  }

  Future<void> _delete(BuildContext context, Event event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить событие?'),
        content: Text(event.title),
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
    final error = await context.read<EventsModel>().delete(event.id);
    if (!context.mounted) return;
    if (error == null) {
      context.read<SavedEventsModel>().remove(event.id);
      context.go('/events');
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? 'Событие удалено')));
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<EventsModel>();
    if (model.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (model.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('О событии')),
        body: LoadErrorView(
          message: model.error!,
          onRetry: () => context.read<EventsModel>().load(),
        ),
      );
    }
    final event = model.byId(id);
    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Событие не найдено')),
        body: const Center(child: Text('Проверьте адрес события')),
      );
    }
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
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _rename(context, event),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Изменить название'),
          ),
          TextButton.icon(
            onPressed: () => _delete(context, event),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Удалить событие'),
          ),
        ],
      ),
    );
  }
}
