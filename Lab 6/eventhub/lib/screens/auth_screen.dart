import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/auth_api.dart';
import '../data/result.dart';
import '../models/events_model.dart';
import '../models/saved_events_model.dart';
import '../models/tickets_model.dart';

/// Форма входа и регистрации через backend.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.initiallyRegistering = false});

  final bool initiallyRegistering;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  late bool isRegistering;
  bool isBusy = false;

  @override
  void initState() {
    super.initState();
    isRegistering = widget.initiallyRegistering;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Введите адрес электронной почты';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Введите корректный адрес';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Введите пароль';
    if (value.length < 6) return 'Пароль должен содержать минимум 6 символов';
    return null;
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => isBusy = true);
    final auth = context.read<AuthApi>();
    final result = isRegistering
        ? await auth.register(
            emailController.text.trim(),
            passwordController.text,
            nameController.text.trim(),
          )
        : await auth.login(
            emailController.text.trim(),
            passwordController.text,
          );
    if (!mounted) return;
    setState(() => isBusy = false);
    switch (result) {
      case Ok():
        context.read<SavedEventsModel>().clear();
        final events = context.read<EventsModel>();
        final tickets = context.read<TicketsModel>();
        if (!events.isLoading) unawaited(events.load(page: 1, search: ''));
        if (!tickets.isLoading) unawaited(tickets.load(page: 1, search: ''));
        context.go('/events');
      case Err(:final message):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(isRegistering ? 'Регистрация' : 'Вход')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              Icon(Icons.event_available, size: 64, color: colors.primary),
              const SizedBox(height: 16),
              Text(
                isRegistering
                    ? 'Создайте аккаунт'
                    : 'Добро пожаловать в EventHub',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isBusy) ...[
                      const LinearProgressIndicator(),
                      const SizedBox(height: 16),
                    ],
                    if (isRegistering) ...[
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Имя',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Введите имя'
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: 'Электронная почта',
                        prefixIcon: Icon(Icons.mail_outline),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: validateEmail,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Пароль',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: [
                        isRegistering
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      validator: validatePassword,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: isBusy ? null : submit,
                      child: Text(
                        isRegistering ? 'Зарегистрироваться' : 'Войти',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: isBusy
                          ? null
                          : () => context.go(
                              isRegistering ? '/login' : '/register',
                            ),
                      child: Text(
                        isRegistering
                            ? 'Уже есть аккаунт? Войти'
                            : 'Нет аккаунта? Зарегистрироваться',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
