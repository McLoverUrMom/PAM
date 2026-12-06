import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../data/event.dart';
import '../data/poster_api.dart';
import '../data/result.dart';
import '../models/events_model.dart';
import '../models/saved_events_model.dart';
import '../widgets/event_info_tile.dart';
import '../widgets/load_error_view.dart';

/// Экран подробностей находит событие по id в модели.
class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key, required this.id});

  final int id;

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  bool _uploading = false;

  Future<void> _uploadPoster(Event event) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'webp'],
        withData: true,
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null) {
        _message('Не удалось прочитать файл');
        return;
      }
      setState(() => _uploading = true);
      final uploaded = await context.read<PosterApi>().upload(bytes, file.name);
      if (!mounted) return;
      if (uploaded is Err<int>) {
        _message(uploaded.message);
        return;
      }
      final posterId = (uploaded as Ok<int>).value;
      final error = await context.read<EventsModel>().update(
        event.copyWith(posterFileId: posterId),
      );
      if (!mounted) return;
      _message(error ?? 'Афиша загружена');
    } catch (_) {
      if (mounted) _message('Не удалось выбрать афишу');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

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
    final id = widget.id;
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
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: event.posterFileId == null
                ? Icon(Icons.event, size: 72, color: colors.onPrimaryContainer)
                : Image.network(
                    context.read<PosterApi>().url(event.posterFileId!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.broken_image_outlined,
                      size: 72,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _uploading ? null : () => _uploadPoster(event),
            icon: _uploading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file_outlined),
            label: Text(
              event.posterFileId == null ? 'Загрузить афишу' : 'Заменить афишу',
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
