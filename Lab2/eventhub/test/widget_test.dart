import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventhub/main.dart';

void main() {
  testWidgets('EventHub opens its start screen', (tester) async {
    await tester.pumpWidget(const EventHubApp());

    expect(find.text('EventHub'), findsOneWidget);
    expect(find.text('Местные события в одном месте'), findsOneWidget);

    final context = tester.element(find.text('EventHub'));
    final theme = Theme.of(context);
    expect(theme.useMaterial3, isTrue);
    expect(
      theme.colorScheme.primary,
      ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)).primary,
    );
  });
}
