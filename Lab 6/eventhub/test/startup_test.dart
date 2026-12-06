import 'package:eventhub/main.dart' as app;
import 'package:eventhub/data/mock_event_repository.dart';
import 'package:eventhub/data/mock_ticket_repository.dart';
import 'package:eventhub/router.dart';
import 'package:eventhub/screens/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('saved token opens events on launch', (tester) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'saved-token'});
    router.go('/login');

    await app.main(
      eventRepository: MockEventRepository(),
      ticketRepository: MockTicketRepository(),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/events');
  });
}
