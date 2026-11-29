import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/app_info.dart';
import '../models/events_model.dart';
import '../widgets/app_intro.dart';
import '../widgets/event_card.dart';
import '../widgets/load_error_view.dart';

/// Афиша из модели; выбранная категория остаётся локальным состоянием.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'Все';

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
      appBar: AppBar(title: const Text(appName)),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: visibleEvents.length + 1,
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
              ],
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
