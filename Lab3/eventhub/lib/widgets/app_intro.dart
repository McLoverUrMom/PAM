import 'package:material_ui/material_ui.dart';

import '../data/app_info.dart';

/// Небольшой повторно используемый блок приветствия.
class AppIntro extends StatelessWidget {
  const AppIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.event, size: 64, color: colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          appDescription,
          textAlign: TextAlign.center,
          style: TextStyle(color: colorScheme.onSurface),
        ),
      ],
    );
  }
}
