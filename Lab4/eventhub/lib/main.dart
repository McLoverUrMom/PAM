import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/app_info.dart';
import 'models/saved_events_model.dart';
import 'router.dart';

void main() => runApp(const EventHubApp());

/// Точка входа приложения и единая тема Material 3.
class EventHubApp extends StatelessWidget {
  const EventHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SavedEventsModel(),
      child: MaterialApp.router(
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
