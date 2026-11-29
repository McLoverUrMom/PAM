import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/app_info.dart';
import 'data/event_repository.dart';
import 'data/mock_event_repository.dart';
import 'data/mock_ticket_repository.dart';
import 'data/ticket_repository.dart';
import 'models/events_model.dart';
import 'models/saved_events_model.dart';
import 'models/tickets_model.dart';
import 'router.dart';

void main() => runApp(const EventHubApp());

/// Точка входа приложения и единая тема Material 3.
class EventHubApp extends StatelessWidget {
  const EventHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<EventRepository>(create: (_) => MockEventRepository()),
        Provider<TicketRepository>(create: (_) => MockTicketRepository()),
        ChangeNotifierProvider(
          create: (context) =>
              EventsModel(context.read<EventRepository>())..load(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              TicketsModel(context.read<TicketRepository>())..load(),
        ),
        ChangeNotifierProvider(create: (_) => SavedEventsModel()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: appName,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
          textTheme: const TextTheme(
            titleLarge: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        routerConfig: router,
      ),
    );
  }
}
