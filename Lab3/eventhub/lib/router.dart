import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/auth_screen.dart';
import 'screens/event_details_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/purchase_screen.dart';
import 'screens/tickets_screen.dart';

/// Единая карта адресов приложения. Создаётся один раз при запуске.
final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const AuthScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const AuthScreen(initiallyRegistering: true),
    ),
    GoRoute(path: '/events', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/events/:id/buy',
      builder: (context, state) =>
          PurchaseScreen(eventId: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/events/:id',
      builder: (context, state) =>
          EventDetailsScreen(id: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/tickets',
      builder: (context, state) => const TicketsScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Страница не найдена')),
    body: Center(child: Text('Не удалось открыть ${state.uri.path}')),
  ),
);
