import 'package:eventhub/data/mock_event_repository.dart';
import 'package:eventhub/models/events_model.dart';
import 'package:eventhub/screens/home_screen.dart';
import 'package:eventhub/widgets/event_card.dart';
import 'package:eventhub/widgets/load_error_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('home shows loading, error and data after retry', (tester) async {
    final repository = MockEventRepository(
      delay: const Duration(milliseconds: 200),
    )..simulateError = true;
    final model = EventsModel(repository);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    final loading = model.load();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await loading;
    await tester.pump();
    expect(find.byType(LoadErrorView), findsOneWidget);
    expect(find.text('Сервер не отвечает — повторите попытку'), findsOneWidget);

    repository.simulateError = false;
    await tester.tap(find.text('Повторить'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.byType(EventCard), findsWidgets);
  });
}
