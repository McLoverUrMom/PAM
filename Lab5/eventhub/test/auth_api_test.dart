import 'package:eventhub/data/api_message.dart';
import 'package:eventhub/data/auth_api.dart';
import 'package:eventhub/data/result.dart';
import 'package:eventhub/data/token_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'login saves token, logout removes it, and no password is stored',
    () async {
      final tokens = TokenStore();
      final api = AuthApi(
        baseUrl: 'http://localhost:8080',
        tokens: tokens,
        client: MockClient((request) async {
          expect(request.url.path, '/auth/login');
          expect(request.body, contains('secret123'));
          return http.Response('{"token":"jwt-test","user":{"id":1}}', 200);
        }),
      );

      expect(await api.login('user@example.com', 'secret123'), isA<Ok<void>>());
      expect(await tokens.read(), 'jwt-test');
      expect((await SharedPreferences.getInstance()).getKeys(), {'auth_token'});
      await api.logout();
      expect(await tokens.read(), isNull);
    },
  );

  test('register sends name and translates duplicate email', () async {
    final api = AuthApi(
      baseUrl: 'http://localhost:8080',
      tokens: TokenStore(),
      client: MockClient((request) async {
        expect(request.url.path, '/auth/register');
        expect(request.body, contains('Анна'));
        return http.Response(
          '{"error":{"code":"EMAIL_TAKEN","message":"duplicate"}}',
          409,
        );
      }),
    );

    final result = await api.register('user@example.com', 'secret123', 'Анна');
    expect(result, isA<Err<void>>());
    expect(
      (result as Err<void>).message,
      'Аккаунт с этим email уже существует',
    );
    expect(await TokenStore().read(), isNull);
  });

  test('invalid success response does not save token', () async {
    final api = AuthApi(
      baseUrl: 'http://localhost:8080',
      tokens: TokenStore(),
      client: MockClient((_) async => http.Response('{"user":{"id":1}}', 200)),
    );

    final result = await api.login('user@example.com', 'secret123');
    expect((result as Err<void>).message, 'Ответ не тот, что обещан');
    expect(await TokenStore().read(), isNull);
  });

  test('malformed error body has a status-based message', () {
    expect(
      apiMessage(http.Response('<html>error</html>', 500)),
      'Ошибка сервера (500)',
    );
  });
}
