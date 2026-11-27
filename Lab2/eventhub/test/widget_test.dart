import 'package:flutter_test/flutter_test.dart';
import 'package:eventhub/main.dart';

void main() {
  testWidgets('EventHub opens its start screen', (tester) async {
    await tester.pumpWidget(const EventHubApp());

    expect(find.text('EventHub'), findsOneWidget);
    expect(find.text('Местные события в одном месте'), findsOneWidget);
  });
}
