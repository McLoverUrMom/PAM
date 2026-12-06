import 'dart:convert';

import 'package:eventhub/data/http_event_repository.dart';
import 'package:eventhub/data/mock_data.dart';
import 'package:eventhub/data/mock_event_repository.dart';
import 'package:eventhub/data/mock_ticket_repository.dart';
import 'package:eventhub/data/page_result.dart';
import 'package:eventhub/data/result.dart';
import 'package:eventhub/data/token_store.dart';
import 'package:eventhub/main.dart';
import 'package:eventhub/models/events_model.dart';
import 'package:eventhub/router.dart';
import 'package:eventhub/widgets/event_card.dart';
import 'package:eventhub/widgets/ticket_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('HTTP pagination sends encoded query and reads totals', () async {
    SharedPreferences.setMockInitialValues({'auth_token': 'jwt'});
    final repository = HttpEventRepository(
      baseUrl: 'http://localhost:8080',
      tokens: TokenStore(),
      client: MockClient((request) async {
        expect(request.url.queryParameters, {
          'page': '2',
          'limit': '5',
          'search': 'живой джаз',
        });
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'items': [
                {
                  'id': 9,
                  'title': 'Живой джаз',
                  'category': 'Музыка',
                  'venue': 'Зал',
                  'dateLabel': 'Завтра',
                  'price': 100,
                  'description': 'Концерт',
                },
              ],
              'page': 2,
              'limit': 5,
              'total': 8,
            }),
          ),
          200,
        );
      }),
    );

    final result = await repository.getPage(
      page: 2,
      limit: 5,
      search: 'живой джаз',
    );
    final page = (result as Ok<PageResult<Event>>).value;
    expect(page.items.single.title, 'Живой джаз');
    expect(page.pageCount, 2);
    expect(page.total, 8);
  });

  test('events model moves pages and resets to page one for search', () async {
    final repository = MockEventRepository(delay: Duration.zero);
    for (var i = 0; i < 13; i++) {
      await repository.create(
        mockEvents.first.copyWith(title: 'Новое событие $i'),
      );
    }
    final model = EventsModel(repository);
    await model.load();
    expect(model.events, hasLength(20));
    expect(model.pageCount, 2);
    await model.nextPage();
    expect(model.page, 2);
    expect(model.events, hasLength(1));
    await model.searchFor('Зимний');
    expect(model.page, 1);
    expect(model.total, 1);
    expect(model.events.single.title, 'Зимний книжный клуб');
    model.dispose();
  });

  testWidgets('event and ticket search update visible cards', (tester) async {
    SharedPreferences.setMockInitialValues({});
    router.go('/login');
    await tester.pumpWidget(
      EventHubApp(
        eventRepository: MockEventRepository(delay: Duration.zero),
        ticketRepository: MockTicketRepository(delay: Duration.zero),
      ),
    );

    router.go('/events');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Зимний');
    await tester.tap(find.byTooltip('Искать'));
    await tester.pumpAndSettle();
    expect(find.byType(EventCard), findsOneWidget);
    expect(find.text('Зимний книжный клуб'), findsOneWidget);

    router.go('/tickets');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '3');
    await tester.tap(find.byTooltip('Искать'));
    await tester.pumpAndSettle();
    expect(find.byType(TicketCard), findsOneWidget);
    expect(find.byTooltip('Удалить билет №102'), findsOneWidget);
  });

}
