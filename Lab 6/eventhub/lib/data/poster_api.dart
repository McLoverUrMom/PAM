import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_message.dart';
import 'result.dart';
import 'token_store.dart';

class PosterApi {
  PosterApi({required this.baseUrl, required this.tokens, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final TokenStore tokens;
  final http.Client _client;

  String url(int id) => '${baseUrl.replaceFirst(RegExp(r'/$'), '')}/files/$id';

  Future<Result<int>> upload(Uint8List bytes, String name) async {
    const maxBytes = 5 * 1024 * 1024;
    if (bytes.isEmpty || bytes.length > maxBytes) {
      return const Err('Размер афиши должен быть от 1 байта до 5 МБ');
    }
    final extension = name.split('.').last.toLowerCase();
    final mimeType = switch (extension) {
      'png' => 'image/png',
      'jpg' || 'jpeg' => 'image/jpeg',
      'webp' => 'image/webp',
      _ => null,
    };
    if (mimeType == null) {
      return const Err('Выберите PNG, JPEG или WebP');
    }
    try {
      final token = await tokens.read();
      if (token == null || token.isEmpty) {
        return const Err('Войдите в аккаунт');
      }
      final request =
          http.MultipartRequest(
              'POST',
              Uri.parse('${baseUrl.replaceFirst(RegExp(r'/$'), '')}/files'),
            )
            ..headers['Authorization'] = 'Bearer $token'
            ..files.add(
              http.MultipartFile.fromBytes(
                'file',
                bytes,
                filename: name,
                contentType: MediaType.parse(mimeType),
              ),
            );
      final response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 15)),
      );
      if (response.statusCode == 401) {
        return const Err('Сессия истекла — войдите снова');
      }
      if (response.statusCode != 201) return Err(apiMessage(response));
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return Ok(json['id'] as int);
    } on SocketException {
      return const Err('Нет сети — повторите попытку');
    } on http.ClientException {
      return const Err('Нет сети — повторите попытку');
    } on TimeoutException {
      return const Err('Сервер не отвечает');
    } on FormatException {
      return const Err('Некорректный ответ сервера');
    } on TypeError {
      return const Err('Некорректный ответ сервера');
    }
  }
}
