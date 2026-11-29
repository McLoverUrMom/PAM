import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/saved_events_model.dart';

/// Постоянная панель разделов, каждый из которых сохраняет свой стек.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: navigationShell.goBranch,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Афиша',
          ),
          const NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'Билеты',
          ),
          NavigationDestination(
            icon: Consumer<SavedEventsModel>(
              builder: (context, savedEvents, child) => Badge.count(
                count: savedEvents.eventIds.length,
                isLabelVisible: savedEvents.eventIds.isNotEmpty,
                child: child,
              ),
              child: const Icon(Icons.person_outline),
            ),
            selectedIcon: const Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}
