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
}
