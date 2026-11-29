import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../data/result.dart';
import '../data/ticket.dart';
import '../data/ticket_repository.dart';

class TicketsModel extends ChangeNotifier {
  TicketsModel(this._repository);

  final TicketRepository _repository;
  List<Ticket> _tickets = [];
  bool _isLoading = false;
  String? _error;

  UnmodifiableListView<Ticket> get tickets => UnmodifiableListView(_tickets);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repository.getAll();
    switch (result) {
      case Ok<List<Ticket>>(:final value):
        _tickets = value;
      case Err<List<Ticket>>(:final message):
        _error = message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> add(Ticket draft) async {
    switch (await _repository.create(draft)) {
      case Ok<Ticket>(:final value):
        _tickets = [..._tickets, value];
        notifyListeners();
        return null;
      case Err<Ticket>(:final message):
        return message;
    }
  }

  Future<String?> update(Ticket ticket) async {
    switch (await _repository.update(ticket)) {
      case Ok<Ticket>(:final value):
        final index = _tickets.indexWhere((item) => item.id == value.id);
        if (index < 0) return 'Билет не найден';
        _tickets = [..._tickets]..[index] = value;
        notifyListeners();
        return null;
      case Err<Ticket>(:final message):
        return message;
    }
  }

  Future<String?> delete(int id) async {
    switch (await _repository.delete(id)) {
      case Ok<bool>(value: true):
        _tickets = _tickets.where((ticket) => ticket.id != id).toList();
        notifyListeners();
        return null;
      case Ok<bool>(value: false):
        return 'Билет не найден';
      case Err<bool>(:final message):
        return message;
    }
  }
}
