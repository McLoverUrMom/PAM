import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';

import 'data/app_info.dart';
import 'data/auth_api.dart';
import 'data/event_repository.dart';
import 'data/http_event_repository.dart';
import 'data/http_ticket_repository.dart';
import 'data/poster_api.dart';
import 'data/ticket_repository.dart';
import 'data/token_store.dart';
import 'models/events_model.dart';
import 'models/saved_events_model.dart';
import 'models/tickets_model.dart';
import 'router.dart';

String get apiBaseUrl {
  const configured = String.fromEnvironment('API_BASE_URL');
  if (configured.isNotEmpty) return configured;
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8080'
      : 'http://localhost:8080';
}

Future<void> main({
  EventRepository? eventRepository,
  TicketRepository? ticketRepository,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  final tokens = TokenStore();
  if (await tokens.read() != null) router.go('/events');
  runApp(
    EventHubApp(
      authApi: AuthApi(baseUrl: apiBaseUrl, tokens: tokens),
      eventRepository: eventRepository,
      ticketRepository: ticketRepository,
    ),
  );
}

/// Точка входа приложения и единая тема Material 3.
class EventHubApp extends StatelessWidget {
  const EventHubApp({
    super.key,
    this.authApi,
    this.eventRepository,
    this.ticketRepository,
  });

  final AuthApi? authApi;
  final EventRepository? eventRepository;
  final TicketRepository? ticketRepository;

  @override
  Widget build(BuildContext context) {
    final tokens = authApi?.tokens ?? TokenStore();
    return MultiProvider(
      providers: [
        Provider<AuthApi>(
          create: (_) =>
              authApi ?? AuthApi(baseUrl: apiBaseUrl, tokens: tokens),
        ),
        Provider<EventRepository>(
          create: (_) =>
              eventRepository ??
              HttpEventRepository(baseUrl: apiBaseUrl, tokens: tokens),
        ),
        Provider<TicketRepository>(
          create: (_) =>
              ticketRepository ??
              HttpTicketRepository(baseUrl: apiBaseUrl, tokens: tokens),
        ),
        Provider<PosterApi>(
          create: (_) => PosterApi(baseUrl: apiBaseUrl, tokens: tokens),
        ),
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
