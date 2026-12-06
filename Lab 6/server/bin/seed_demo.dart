import 'dart:convert';
import 'dart:io';

const demoEmail = 'demo@eventhub.test';
const demoPassword = 'Demo12345!';

const _titles = <String>[
  'Вечер живой музыки',
  'Городской театральный фестиваль',
  'Мастер-класс по Flutter',
  'Ночной забег в парке',
  'Джаз на крыше',
  'Современная сцена',
  'Открытая лекция о дизайне',
  'Велопрогулка по городу',
  'Камерный концерт',
  'Театр под открытым небом',
  'Встреча разработчиков',
  'Турнир по настольному теннису',
  'Музыкальный пикник',
  'Фестиваль коротких пьес',
  'Практикум по мобильным приложениям',
  'Утренний забег',
  'Акустический вечер',
  'Импровизация на сцене',
  'Лекция о цифровой безопасности',
  'Спортивный выходной',
  'Концерт молодых исполнителей',
  'Театральная премьера',
];

Future<void> main(List<String> args) async {
  final baseUrl = args.isEmpty ? 'http://localhost:8080' : args.first;
  final api = _DemoApi(baseUrl);
  try {
    final registration = await api.request('POST', '/auth/register', body: {
      'email': demoEmail,
      'password': demoPassword,
      'name': 'Демонстрационный пользователь',
    });
    if (registration.status != 201 && registration.status != 409) {
      throw StateError(
          'Регистрация: ${registration.status} ${registration.data}');
    }

    final login = await api.request('POST', '/auth/login', body: {
      'email': demoEmail,
      'password': demoPassword,
    });
    if (login.status != 200) {
      throw StateError('Вход: ${login.status} ${login.data}');
    }
    api.token = login.data['token'] as String;

    final list = await api.request('GET', '/events?limit=100');
    if (list.status != 200) {
      throw StateError('Список событий: ${list.status} ${list.data}');
    }
    final existing = {
      for (final event in list.data['items'] as List<dynamic>)
        (event as Map<String, dynamic>)['title'] as String: event['id'] as int,
    };

    for (var i = 0; i < _titles.length; i++) {
      final title = _titles[i];
      if (existing.containsKey(title)) continue;
      final category = ['Музыка', 'Театр', 'Образование', 'Спорт'][i % 4];
      final venue = [
        'Центральный зал',
        'Городской театр',
        'Технопарк',
        'Парк Долина'
      ][i % 4];
      final date = DateTime.now().add(Duration(days: 7 + i * 3));
      final created = await api.request('POST', '/events', body: {
        'title': title,
        'category': category,
        'venue': venue,
        'dateLabel':
            '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
        'price': i % 5 == 0 ? 0 : 100 + i * 20,
        'description':
            'Демонстрационное событие EventHub. Подробности, поиск и покупка билета доступны в приложении.',
      });
      if (created.status != 201) {
        throw StateError(
            'Создание "$title": ${created.status} ${created.data}');
      }
      existing[title] = created.data['id'] as int;
    }

    final ticketList = await api.request('GET', '/tickets?limit=100');
    if (ticketList.status != 200) {
      throw StateError(
          'Список билетов: ${ticketList.status} ${ticketList.data}');
    }
    final firstEventId = existing[_titles.first]!;
    final hasTicket = (ticketList.data['items'] as List<dynamic>).any(
      (ticket) => (ticket as Map<String, dynamic>)['eventId'] == firstEventId,
    );
    if (!hasTicket) {
      final ticket = await api.request('POST', '/tickets', body: {
        'eventId': firstEventId,
        'quantity': 2,
      });
      if (ticket.status != 201) {
        throw StateError('Создание билета: ${ticket.status} ${ticket.data}');
      }
    }

    stdout.writeln(
        'Демо готово. Событий в базе: ${existing.length}; билет на первое событие доступен.');
    stdout.writeln('Вход: $demoEmail / $demoPassword');
  } finally {
    api.close();
  }
}

class _DemoApi {
  _DemoApi(this.baseUrl);

  final String baseUrl;
  final HttpClient _client = HttpClient();
  String? token;

  Future<_ApiResponse> request(
    String method,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final request = await _client.openUrl(method, Uri.parse('$baseUrl$path'));
    request.headers.contentType = ContentType.json;
    if (token != null) request.headers.set('Authorization', 'Bearer $token');
    if (body != null) request.write(jsonEncode(body));
    final response = await request.close();
    final raw = await utf8.decoder.bind(response).join();
    return _ApiResponse(
        response.statusCode, jsonDecode(raw) as Map<String, dynamic>);
  }

  void close() => _client.close();
}

class _ApiResponse {
  const _ApiResponse(this.status, this.data);

  final int status;
  final Map<String, dynamic> data;
}
