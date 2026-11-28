import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Демонстрационный профиль с переходами по адресам.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.person_outline),
            title: Text('Гость EventHub'),
            subtitle: Text('Демонстрационный профиль'),
          ),
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: const Text('Афиша'),
            onTap: () => context.go('/events'),
          ),
          ListTile(
            leading: const Icon(Icons.confirmation_number_outlined),
            title: const Text('Мои билеты'),
            onTap: () => context.go('/tickets'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Выйти'),
            onTap: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
