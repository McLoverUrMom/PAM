import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/event_repository.dart';
import '../data/auth_api.dart';
import '../data/mock_event_repository.dart';
import '../data/mock_ticket_repository.dart';
import '../data/ticket_repository.dart';
import '../models/events_model.dart';
import '../models/saved_events_model.dart';
import '../widgets/load_error_view.dart';

/// Профиль и сохранённые события.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _simulateNetworkFailure = false;

  void _setNetworkFailure(bool value) {
    (context.read<EventRepository>() as MockEventRepository).simulateError =
        value;
    (context.read<TicketRepository>() as MockTicketRepository).simulateError =
        value;
    setState(() => _simulateNetworkFailure = value);
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Выйти из аккаунта?'),
        content: const Text('Для продолжения потребуется снова войти.'),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext, rootNavigator: true).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext, rootNavigator: true).pop(true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !context.mounted) return;
    await context.read<AuthApi>().logout();
    if (!context.mounted) return;
    context.read<SavedEventsModel>().clear();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final usesMockRepositories =
        context.read<EventRepository>() is MockEventRepository &&
        context.read<TicketRepository>() is MockTicketRepository;
    final savedIds = context.watch<SavedEventsModel>().eventIds;
    final eventsModel = context.watch<EventsModel>();
    final savedEvents = eventsModel.events.where(
      (event) => savedIds.contains(event.id),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.person_outline),
            title: Text('Профиль EventHub'),
            subtitle: Text('Ваши события и билеты'),
          ),
          ListTile(
            leading: const Icon(Icons.bookmark),
            title: const Text('Сохранённые события'),
            subtitle: Text('Всего: ${savedIds.length}'),
          ),
          if (usesMockRepositories)
            SwitchListTile(
              secondary: const Icon(Icons.wifi_off_outlined),
              title: const Text('Симулировать сбой сети'),
              subtitle: const Text(
                'Для проверки ошибки обновите афишу или билеты',
              ),
              value: _simulateNetworkFailure,
              onChanged: _setNetworkFailure,
            ),
          if (eventsModel.isLoading)
            const ListTile(title: Center(child: CircularProgressIndicator())),
          if (eventsModel.error != null)
            SizedBox(
              height: 160,
              child: LoadErrorView(
                message: eventsModel.error!,
                onRetry: () => context.read<EventsModel>().load(),
              ),
            ),
          if (!eventsModel.isLoading &&
              eventsModel.error == null &&
              savedIds.isEmpty)
            const ListTile(title: Text('Пока нет сохранённых событий')),
          if (!eventsModel.isLoading && eventsModel.error == null)
            for (final event in savedEvents)
              ListTile(
                key: ValueKey(event.id),
                title: Text(event.title),
                subtitle: Text(event.dateLabel),
                onTap: () => context.go('/events/${event.id}'),
                trailing: IconButton(
                  tooltip: 'Удалить ${event.title} из сохранённого',
                  icon: const Icon(Icons.bookmark_remove_outlined),
                  onPressed: () =>
                      context.read<SavedEventsModel>().remove(event.id),
                ),
              ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Выйти'),
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }
}
