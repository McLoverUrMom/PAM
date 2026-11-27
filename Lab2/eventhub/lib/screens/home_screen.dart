import 'package:material_ui/material_ui.dart';

import '../data/app_info.dart';
import '../widgets/app_intro.dart';

/// Стартовый экран каркаса проекта.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(appName)),
      body: const Center(child: AppIntro()),
    );
  }
}
