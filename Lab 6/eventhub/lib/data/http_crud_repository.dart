import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_message.dart';
import 'page_result.dart';
import 'result.dart';
import 'token_store.dart';

typedef JsonReader<T> = T Function(Map<String, dynamic> json);
typedef JsonWriter<T> = Map<String, Object?> Function(T value);

class HttpCrudRepository<T> {
  HttpCrudRepository({
    required this.baseUrl,
    required this.tokens,
    required this.path,
    required this.fromJson,
    required this.toJson,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final TokenStore tokens;
  final String path;
  final JsonReader<T> fromJson;
  final JsonWriter<T> toJson;
  final http.Client _client;

  static const _timeout = Duration(seconds: 8);

  Future<Result<List<T>>> getAll() => _request('GET', path, (response) {
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>;
    return items
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  });

  Future<Result<PageResult<T>>> getPage({
    required int page,
    required int limit,
    String search = '',
  }) => _request(
    'GET',
    Uri(
      path: path,
      queryParameters: {
        'page': '$page',
        'limit': '$limit',
        if (search.isNotEmpty) 'search': search,
      },
    ).toString(),
    (response) {
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final responsePage = data['page'] as int;
      final responseLimit = data['limit'] as int;
      final responseTotal = data['total'] as int;
      if (responsePage < 1 || responseLimit < 1 || responseTotal < 0) {
        throw const FormatException('Invalid page metadata');
      }
      return PageResult<T>(
        items: (data['items'] as List<dynamic>)
            .map((item) => fromJson(item as Map<String, dynamic>))
            .toList(growable: false),
        page: responsePage,
        limit: responseLimit,
        total: responseTotal,
      );
    },
  );

  Future<Result<T>> getById(int id) => _request(
    'GET',
    '$path/$id',
    (response) => fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    ),
  );

  Future<Result<T>> create(T value) => _request(
    'POST',
    path,
    (response) => fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    ),
    body: toJson(value),
    successStatus: 201,
  );

  Future<Result<T>> updateById(T value, int id) => _request(
    'PUT',
    '$path/$id',
    (response) => fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    ),
    body: toJson(value),
  );

  Future<Result<bool>> delete(int id) =>
      _request('DELETE', '$path/$id', (_) => true, successStatus: 204);

  Future<Result<R>> _request<R>(
    String method,
    String resource,
    R Function(http.Response response) parse, {
    Map<String, Object?>? body,
    int successStatus = 200,
  }) async {
    try {
      final token = await tokens.read();
      if (token == null || token.isEmpty) {
        return const Err('Войдите в аккаунт');
      }
      final uri = Uri.parse(
        '${baseUrl.replaceFirst(RegExp(r'/$'), '')}$resource',
      );
      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      final pending = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(uri, headers: headers, body: jsonEncode(body)),
        'PUT' => _client.put(uri, headers: headers, body: jsonEncode(body)),
        'DELETE' => _client.delete(uri, headers: headers),
        _ => throw ArgumentError.value(method),
      };
      final response = await pending.timeout(_timeout);
      if (response.statusCode == 401) {
        return const Err('Сессия истекла — войдите снова');
      }
      if (response.statusCode != successStatus) {
        return Err(apiMessage(response));
      }
      return Ok(parse(response));
    } on SocketException {
      return const Err('Нет сети — повторите попытку');
    } on http.ClientException {
      return const Err('Нет сети — повторите попытку');
    } on TimeoutException {
      return const Err('Сервер не отвечает');
    } on FormatException {
      return const Err('Ответ не тот, что обещан');
    } on TypeError {
      return const Err('Ответ не тот, что обещан');
    }
  }
}
