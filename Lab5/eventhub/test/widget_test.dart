import 'package:eventhub/data/mock_data.dart';
import 'package:eventhub/data/auth_api.dart';
import 'package:eventhub/data/token_store.dart';
import 'package:eventhub/main.dart';
import 'package:eventhub/models/tickets_model.dart';
import 'package:eventhub/router.dart';
import 'package:eventhub/screens/auth_screen.dart';
import 'package:eventhub/screens/event_details_screen.dart';
import 'package:eventhub/screens/home_screen.dart';
import 'package:eventhub/screens/profile_screen.dart';
import 'package:eventhub/screens/purchase_screen.dart';
import 'package:eventhub/screens/tickets_screen.dart';
import 'package:eventhub/widgets/event_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

AuthApi demoAuthApi() => AuthApi(
  baseUrl: 'http://localhost:8080',
  tokens: TokenStore(),
  client: MockClient(
    (request) async => http.Response(
      '{"token":"test-token","user":{"id":1}}',
      request.url.path == '/auth/register' ? 201 : 200,
    ),
  ),
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    router.go('/login');
  });

  testWidgets('start at login and open events after valid input', (
    tester,
  ) async {
    await tester.pumpWidget(EventHubApp(authApi: demoAuthApi()));
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await tester.pump();
    expect(find.text('Введите адрес электронной почты'), findsOneWidget);
    expect(find.text('Введите пароль'), findsOneWidget);

    final emailField = find.byType(TextFormField).at(0);
    final passwordField = find.byType(TextFormField).at(1);
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: emailField, matching: find.byType(TextField)),
          )
          .keyboardType,
      TextInputType.emailAddress,
    );
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: passwordField,
              matching: find.byType(TextField),
            ),
          )
          .obscureText,
      isTrue,
    );

    await tester.enterText(emailField, 'wrong-address');
    await tester.enterText(passwordField, '12345');
    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await tester.pump();
    expect(find.text('Введите корректный адрес'), findsOneWidget);
    expect(
      find.text('Пароль должен содержать минимум 6 символов'),
      findsOneWidget,
    );
    expect(find.byType(AuthScreen), findsOneWidget);

    await tester.enterText(emailField, 'user@example.com');
    await tester.enterText(passwordField, 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/events');
    expect(router.canPop(), isFalse);
    expect(mockEvents, hasLength(8));

    final context = tester.element(find.text('EventHub'));
    expect(Theme.of(context).useMaterial3, isTrue);
  });

  testWidgets('registration requires a name and accepts valid demo data', (
    tester,
  ) async {
    await tester.pumpWidget(EventHubApp(authApi: demoAuthApi()));
    router.go('/register');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(1), 'new@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Зарегистрироваться'));
    await tester.pump();
    expect(find.text('Введите имя'), findsOneWidget);
    expect(find.byType(AuthScreen), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Анна');
    await tester.tap(find.widgetWithText(FilledButton, 'Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/events');
    expect(router.canPop(), isFalse);
  });

  testWidgets('failed login stays on form and shows translated server error', (
    tester,
  ) async {
    final auth = AuthApi(
      baseUrl: 'http://localhost:8080',
      tokens: TokenStore(),
      client: MockClient(
        (_) async => http.Response(
          '{"error":{"code":"UNAUTHORIZED","message":"Invalid password"}}',
          401,
        ),
      ),
    );
    await tester.pumpWidget(EventHubApp(authApi: auth));
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong123');
    await tester.tap(find.widgetWithText(FilledButton, 'Войти'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('Неверный email или пароль'), findsOneWidget);
    expect(await TokenStore().read(), isNull);
  });

  testWidgets('all main screens have addresses', (tester) async {
    await tester.pumpWidget(const EventHubApp());

    router.go('/register');
    await tester.pumpAndSettle();
    expect(find.text('Создайте аккаунт'), findsOneWidget);

    router.go('/tickets');
    await tester.pumpAndSettle();
    expect(find.byType(TicketsScreen), findsOneWidget);
    expect(find.text('360 MDL'), findsOneWidget);

    router.go('/profile');
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.tap(find.text('Афиша'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('event id opens details and purchase from the address', (
    tester,
  ) async {
    await tester.pumpWidget(const EventHubApp());
    router.go('/events');
    await tester.pumpAndSettle();

    await tester.tap(find.byType(EventCard).first);
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsOneWidget);
    expect(find.text('Вечер живой музыки'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Купить билет'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Купить билет'));
    await tester.pumpAndSettle();
    expect(find.byType(PurchaseScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    router.go('/events/7');
    await tester.pumpAndSettle();
    expect(find.text('Зимний книжный клуб'), findsOneWidget);
    expect(find.text('Вечер живой музыки'), findsNothing);
  });

  testWidgets('direct event link resolves its id and tickets remain mock', (
    tester,
  ) async {
    await tester.pumpWidget(const EventHubApp());
    router.go('/events/7/buy');
    await tester.pumpAndSettle();
    expect(find.byType(PurchaseScreen), findsOneWidget);
    expect(find.text('Зимний книжный клуб'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Посмотреть мои билеты'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Посмотреть мои билеты'));
    await tester.pumpAndSettle();
    expect(find.byType(TicketsScreen), findsOneWidget);
    expect(find.text('360 MDL'), findsOneWidget);

    router.go('/events/999');
    await tester.pumpAndSettle();
    expect(find.text('Событие не найдено'), findsOneWidget);
  });

  testWidgets('category filter still works', (tester) async {
    await tester.pumpWidget(const EventHubApp());
    router.go('/events');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Спорт'));
    await tester.pump();
    expect(find.byType(EventCard), findsOneWidget);
    expect(find.text('Городской забег'), findsOneWidget);
  });

  testWidgets('saving an event updates the shared profile and can be undone', (
    tester,
  ) async {
    await tester.pumpWidget(const EventHubApp());
    router.go('/events/1');
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Сохранить событие'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Сохранить событие'));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('«Вечер живой музыки» сохранено'), findsOneWidget);
    expect(find.byType(EventDetailsScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/events/1');

    await tester.tap(find.text('Профиль').last);
    await tester.pumpAndSettle();
    expect(find.text('Всего: 1'), findsOneWidget);
    expect(find.text('Вечер живой музыки'), findsOneWidget);

    await tester.tap(
      find.byTooltip('Удалить Вечер живой музыки из сохранённого'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Всего: 0'), findsOneWidget);
    expect(find.text('Пока нет сохранённых событий'), findsOneWidget);
  });

  testWidgets('logout requires confirmation and can be cancelled', (
    tester,
  ) async {
    await tester.pumpWidget(const EventHubApp());
    router.go('/events/1');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Профиль').last);
    await tester.pumpAndSettle();

    final logoutTile = find.widgetWithText(ListTile, 'Выйти');
    await tester.tap(logoutTile);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Выйти из аккаунта?'), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/profile');

    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.tap(logoutTile);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.tap(logoutTile);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Выйти'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/login');
    expect(router.canPop(), isFalse);
  });

  testWidgets('purchase validates quantity and saves a ticket', (tester) async {
    await tester.pumpWidget(const EventHubApp());
    router.go('/events/1/buy');
    await tester.pumpAndSettle();

    final quantityField = find.byType(TextFormField);
    expect(quantityField, findsOneWidget);
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: quantityField,
              matching: find.byType(TextField),
            ),
          )
          .keyboardType,
      TextInputType.number,
    );

    await tester.tap(find.text('Подтвердить заказ'));
    await tester.pump();
    expect(find.text('Введите количество билетов'), findsOneWidget);
    expect(find.byType(PurchaseScreen), findsOneWidget);

    await tester.enterText(quantityField, '0');
    await tester.tap(find.text('Подтвердить заказ'));
    await tester.pump();
    expect(find.text('Укажите от 1 до 10 билетов'), findsOneWidget);

    await tester.enterText(quantityField, '11');
    await tester.tap(find.text('Подтвердить заказ'));
    await tester.pump();
    expect(find.text('Укажите от 1 до 10 билетов'), findsOneWidget);

    await tester.enterText(quantityField, '2a');
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: quantityField,
              matching: find.byType(TextField),
            ),
          )
          .controller!
          .text,
      '2',
    );
    await tester.tap(find.text('Подтвердить заказ'));
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsOneWidget);
    expect(find.textContaining('итого 360 MDL'), findsOneWidget);
    final tickets = tester
        .element(find.byType(EventDetailsScreen))
        .read<TicketsModel>()
        .tickets;
    expect(tickets, hasLength(3));
    expect(tickets.last.eventId, 1);
    expect(tickets.last.quantity, 2);
    expect(mockTickets, hasLength(2));
    router.go('/tickets');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Удалить билет №103'), findsOneWidget);
  });

  testWidgets('tabs preserve their state and login stays outside the shell', (
    tester,
  ) async {
    await tester.pumpWidget(const EventHubApp());
    expect(find.byType(NavigationBar), findsNothing);

    router.go('/events');
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.text('Спорт'));
    await tester.pump();
    expect(find.byType(EventCard), findsOneWidget);

    await tester.tap(find.text('Билеты').last);
    await tester.pumpAndSettle();
    expect(find.byType(TicketsScreen), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );

    await tester.tap(find.text('Профиль').last);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.tap(find.text('Афиша'));
    await tester.pumpAndSettle();
    expect(find.byType(EventCard), findsOneWidget);
    expect(find.text('Городской забег'), findsOneWidget);

    await tester.tap(find.byType(EventCard).first);
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Билеты').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Афиша'));
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsOneWidget);
    expect(find.text('Городской забег'), findsOneWidget);

    router.go('/login');
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
