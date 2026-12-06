import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/app_info.dart';
import '../data/event.dart';
import '../models/events_model.dart';
import '../widgets/app_intro.dart';
import '../widgets/event_card.dart';
import '../widgets/load_error_view.dart';
import '../widgets/page_controls.dart';
import '../widgets/search_box.dart';

/// Афиша из модели; выбранная категория остаётся локальным состоянием.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'Все';

  Future<void> _addEvent() async {
    var draftTitle = '';
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Новое событие'),
        content: TextFormField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Название'),
          onChanged: (value) => draftTitle = value.trim(),
          onFieldSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              Navigator.pop(dialogContext, value.trim());
            }
          },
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
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
    if (!mounted || title == null) return;
    final error = await context.read<EventsModel>().add(
      Event(
        id: 0,
        title: title,
        category: 'Другое',
        venue: 'Место уточняется',
        dateLabel: 'Дата уточняется',
        price: 0,
        description: 'Описание скоро появится.',
      ),
    );
    if (!mounted) return;
    if (error == null) setState(() => selectedCategory = 'Все');
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? 'Событие добавлено')));
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<EventsModel>();
    if (model.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (model.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text(appName)),
        body: LoadErrorView(
          message: model.error!,
          onRetry: () => context.read<EventsModel>().load(),
        ),
      );
    }
    final events = model.events;
    final categories = <String>{
      'Все',
      ...events.map((event) => event.category),
    };
    final visibleEvents = events
        .where(
          (event) =>
              selectedCategory == 'Все' || event.category == selectedCategory,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(appName),
        actions: [
          IconButton(
            tooltip: 'Обновить афишу',
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<EventsModel>().load(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEvent,
        icon: const Icon(Icons.add),
        label: const Text('Добавить событие'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: visibleEvents.length + 2,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: AppIntro()),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Афиша событий',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                SearchBox(
                  label: 'Поиск событий',
                  query: model.search,
                  onSearch: (query) {
                    setState(() => selectedCategory = 'Все');
                    model.searchFor(query);
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final category in categories) ...[
                        ChoiceChip(
                          label: Text(category),
                          selected: selectedCategory == category,
                          onSelected: (_) =>
                              setState(() => selectedCategory = category),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (visibleEvents.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('События не найдены')),
                  ),
              ],
            );
          }
          if (index == visibleEvents.length + 1) {
            return PageControls(
              page: model.page,
              pageCount: model.pageCount,
              total: model.total,
              onPrevious: model.page > 1 ? model.previousPage : null,
              onNext: model.page < model.pageCount ? model.nextPage : null,
            );
          }
          final event = visibleEvents[index - 1];
          return EventCard(
            key: ValueKey(event.id),
            event: event,
            onTap: () => context.push('/events/${event.id}'),
          );
        },
      ),
    );
  }
}
