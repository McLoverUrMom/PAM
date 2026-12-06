import 'dart:convert';
import 'dart:typed_data';

import 'package:eventhub/data/poster_api.dart';
import 'package:eventhub/data/result.dart';
import 'package:eventhub/data/token_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'auth_token': 'jwt'}));

  test('uploads an image using authenticated multipart request', () async {
    final api = PosterApi(
      baseUrl: 'http://localhost:8080/',
      tokens: TokenStore(),
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/files');
        expect(request.headers['authorization'], 'Bearer jwt');
        expect(
          request.headers['content-type'],
          contains('multipart/form-data'),
        );
        expect(request.body, contains('poster.png'));
        return http.Response(jsonEncode({'id': 7}), 201);
      }),
    );

    final result = await api.upload(
      Uint8List.fromList([1, 2, 3]),
      'poster.png',
    );
    expect((result as Ok<int>).value, 7);
    expect(api.url(7), 'http://localhost:8080/files/7');
  });

  test('rejects unsupported and oversized files before sending', () async {
    final api = PosterApi(
      baseUrl: 'http://localhost:8080',
      tokens: TokenStore(),
      client: MockClient((_) async => fail('No HTTP request expected')),
    );
    expect(await api.upload(Uint8List(1), 'poster.svg'), isA<Err<int>>());
    expect(
      await api.upload(Uint8List(5 * 1024 * 1024 + 1), 'poster.png'),
      isA<Err<int>>(),
    );
  });
}
