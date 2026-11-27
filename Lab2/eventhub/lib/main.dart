import 'package:material_ui/material_ui.dart';

import 'data/app_info.dart';
import 'screens/home_screen.dart';

void main() => runApp(const EventHubApp());

/// Точка входа приложения; содержимое стартового экрана вынесено в screens/.
class EventHubApp extends StatelessWidget {
  const EventHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: appName, home: HomeScreen());
  }
}
