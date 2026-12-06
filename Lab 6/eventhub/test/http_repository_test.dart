import 'dart:convert';

import 'package:eventhub/data/event.dart';
import 'package:eventhub/data/http_event_repository.dart';
import 'package:eventhub/data/http_ticket_repository.dart';
import 'package:eventhub/data/result.dart';
import 'package:eventhub/data/ticket.dart';
import 'package:eventhub/data/token_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const event = Event(
    id: 4,
    title: 'Концерт',
    category: 'Музыка',
    venue: 'Зал',
    dateLabel: 'Завтра',
    price: 100,
    description: 'Описание',
  );
  final eventJson = {
    'id': 4,
    'title': 'Концерт',
    'category': 'Музыка',
    'venue': 'Зал',
    'dateLabel': 'Завтра',
    'price': 100,
    'description': 'Описание',
  };

  setUp(() => SharedPreferences.setMockInitialValues({'auth_token': 'jwt'}));

  test('event repository sends JWT and supports all CRUD methods', () async {
    final requests = <String>[];
    final repository = HttpEventRepository(
      baseUrl: 'http://localhost:8080/',
      tokens: TokenStore(),
      client: MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer jwt');
        requests.add('${request.method} ${request.url.path}');
        if (request.method == 'GET' && request.url.path == '/events') {
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'items': [eventJson],
                'page': 1,
                'limit': 20,
                'total': 1,
              }),
            ),
            200,
          );
        }
        if (request.method == 'DELETE') return http.Response('', 204);
        if (request.method == 'POST' || request.method == 'PUT') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['title'], 'Концерт');
          expect(body.containsKey('id'), isFalse);
        }
        return http.Response.bytes(
          utf8.encode(jsonEncode(eventJson)),
          request.method == 'POST' ? 201 : 200,
        );
      }),
    );

    expect(
      (await repository.getAll() as Ok<List<Event>>).value.single.title,
      event.title,
    );
    expect((await repository.getById(4) as Ok<Event>).value.id, 4);
    expect((await repository.create(event) as Ok<Event>).value.id, 4);
    expect((await repository.update(event) as Ok<Event>).value.id, 4);
    expect((await repository.delete(4) as Ok<bool>).value, isTrue);
    expect(requests, [
      'GET /events',
      'GET /events/4',
      'POST /events',
      'PUT /events/4',
      'DELETE /events/4',
    ]);
  });

  test(
    'ticket repository parses data and reports API and response errors',
    () async {
      final repository = HttpTicketRepository(
        baseUrl: 'http://localhost:8080',
        tokens: TokenStore(),
        client: MockClient((request) async {
          if (request.method == 'GET' && request.url.path == '/tickets/1') {
            return http.Response('{"id":1,"eventId":4,"quantity":2}', 200);
          }
          if (request.method == 'POST') {
            return http.Response(
              '{"error":{"code":"VALIDATION_ERROR","message":"bad"}}',
              400,
            );
          }
          if (request.method == 'PUT') {
            return http.Response('{"items":[]}', 200);
          }
          return http.Response(
            '{"error":{"code":"NOT_FOUND","message":"missing"}}',
            404,
          );
        }),
      );

      expect((await repository.getById(1) as Ok<Ticket>).value.quantity, 2);
      expect(
        (await repository.create(
          const Ticket(id: 0, eventId: 4, quantity: 2),
        ) as Err<Ticket>).message,
        'Отправленные данные недействительны',
      );
      expect(
        (await repository.update(
          const Ticket(id: 1, eventId: 4, quantity: 2),
        ) as Err<Ticket>).message,
        'Ответ не тот, что обещан',
      );
      expect(
        (await repository.delete(99) as Err<bool>).message,
        'Запись не существует',
      );
    },
  );

  test(
    'missing token prevents the request; expired token is reported',
    () async {
      await TokenStore().clear();
      final repository = HttpEventRepository(
        baseUrl: 'http://localhost:8080',
        tokens: TokenStore(),
        client: MockClient((_) async => http.Response('', 401)),
      );
      expect(
        (await repository.getAll() as Err<List<Event>>).message,
        'Войдите в аккаунт',
      );
      await TokenStore().save('expired');
      expect(
        (await repository.getAll() as Err<List<Event>>).message,
        'Сессия истекла — войдите снова',
      );
    },
  );
}
