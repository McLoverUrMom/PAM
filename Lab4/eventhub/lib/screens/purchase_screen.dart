import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/event.dart';
import '../data/ticket.dart';
import '../models/events_model.dart';
import '../models/tickets_model.dart';
import '../widgets/load_error_view.dart';

/// Форма покупки билетов для события из адреса.
class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key, required this.eventId});

  final int eventId;

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  String? _validateQuantity(String? value) {
    final quantity = int.tryParse(value?.trim() ?? '');
    if (quantity == null) return 'Введите количество билетов';
    if (quantity < 1 || quantity > 10) return 'Укажите от 1 до 10 билетов';
    return null;
  }

  Future<void> _submit(Event event) async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    final quantity = int.parse(_quantityController.text.trim());
    setState(() => _isSubmitting = true);
    final error = await context.read<TicketsModel>().add(
      Ticket(id: 0, eventId: event.id, quantity: quantity),
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    final total = event.price * quantity;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Заказ подтверждён: $quantity бил. на ${event.title}, '
          'итого $total MDL',
        ),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<EventsModel>();
    if (model.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (model.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Покупка билета')),
        body: LoadErrorView(
          message: model.error!,
          onRetry: () => context.read<EventsModel>().load(),
        ),
      );
    }
    final event = model.byId(widget.eventId);
    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Событие не найдено')),
        body: const Center(child: Text('Проверьте адрес события')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Покупка билета')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(event.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(event.venue),
            Text(event.dateLabel),
            const SizedBox(height: 12),
            Text(
              event.price == 0 ? 'Бесплатно' : '${event.price} MDL за билет',
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(
                labelText: 'Количество билетов',
                hintText: 'От 1 до 10',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.done,
              validator: _validateQuantity,
              onFieldSubmitted: (_) => _submit(event),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _isSubmitting ? null : () => _submit(event),
              child: _isSubmitting
                  ? const CircularProgressIndicator()
                  : const Text('Подтвердить заказ'),
            ),
            const SizedBox(height: 8),
            const Text(
              'После подтверждения билет появится в разделе «Мои билеты».',
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.go('/tickets'),
              icon: const Icon(Icons.confirmation_number_outlined),
              label: const Text('Посмотреть мои билеты'),
            ),
          ],
        ),
      ),
    );
  }
}
