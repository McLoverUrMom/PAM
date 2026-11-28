import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../data/app_info.dart';
import '../data/mock_data.dart';
import '../widgets/app_intro.dart';
import '../widgets/event_card.dart';

/// Главный экран с локальным списком и фильтром категорий.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'Все';

  @override
  Widget build(BuildContext context) {
    final categories = <String>{
      'Все',
      ...mockEvents.map((event) => event.category),
    };
    final visibleEvents = mockEvents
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
            tooltip: 'Мои билеты',
            icon: const Icon(Icons.confirmation_number_outlined),
            onPressed: () => context.go('/tickets'),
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
            event: event,
            onTap: () => context.push('/events/${event.id}'),
          );
        },
      ),
    );
  }
}
