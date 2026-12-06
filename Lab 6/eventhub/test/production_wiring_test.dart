import 'package:eventhub/data/event_repository.dart';
import 'package:eventhub/data/http_event_repository.dart';
import 'package:eventhub/data/http_ticket_repository.dart';
import 'package:eventhub/data/ticket_repository.dart';
import 'package:eventhub/main.dart';
import 'package:eventhub/router.dart';
import 'package:eventhub/screens/auth_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('application uses HTTP repositories by default', (tester) async {
    SharedPreferences.setMockInitialValues({});
    router.go('/login');
    await tester.pumpWidget(const EventHubApp());

    final context = tester.element(find.byType(AuthScreen));
    expect(context.read<EventRepository>(), isA<HttpEventRepository>());
    expect(context.read<TicketRepository>(), isA<HttpTicketRepository>());
  });
}
