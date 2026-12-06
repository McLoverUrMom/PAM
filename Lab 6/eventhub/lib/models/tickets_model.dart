import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../data/result.dart';
import '../data/page_result.dart';
import '../data/ticket.dart';
import '../data/ticket_repository.dart';

class TicketsModel extends ChangeNotifier {
  TicketsModel(this._repository);

  final TicketRepository _repository;
  List<Ticket> _tickets = [];
  bool _isLoading = false;
  String? _error;
  int _page = 1;
  int _total = 0;
  String _search = '';
  int _requestSequence = 0;

  static const pageSize = 20;

  UnmodifiableListView<Ticket> get tickets => UnmodifiableListView(_tickets);
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get page => _page;
  int get total => _total;
  int get pageCount => _total == 0 ? 1 : (_total + pageSize - 1) ~/ pageSize;
  String get search => _search;

  Future<void> load({int? page, String? search}) async {
    _page = page ?? _page;
    _search = search ?? _search;
    final request = ++_requestSequence;
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repository.getPage(
      page: _page,
      limit: pageSize,
      search: _search,
    );
    if (request != _requestSequence) return;
    switch (result) {
      case Ok<PageResult<Ticket>>(value: final resultPage):
        _tickets = resultPage.items;
        _page = resultPage.page;
        _total = resultPage.total;
      case Err<PageResult<Ticket>>(:final message):
        _error = message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> searchFor(String query) => load(page: 1, search: query.trim());

  Future<void> nextPage() =>
      _page < pageCount && !_isLoading ? load(page: _page + 1) : Future.value();

  Future<void> previousPage() =>
      _page > 1 && !_isLoading ? load(page: _page - 1) : Future.value();

  Future<String?> add(Ticket draft) async {
    switch (await _repository.create(draft)) {
      case Ok<Ticket>(:final value):
        if (_search.isNotEmpty || _page > 1 || _tickets.length >= pageSize) {
          await load(page: 1);
          return null;
        }
        _tickets = [..._tickets, value];
        _total++;
        notifyListeners();
        return null;
      case Err<Ticket>(:final message):
        return message;
    }
  }

  Future<String?> update(Ticket ticket) async {
    switch (await _repository.update(ticket)) {
      case Ok<Ticket>(:final value):
        if (_search.isNotEmpty) {
          await load();
          return null;
        }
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
        _total = _total > 0 ? _total - 1 : 0;
        if (_page > 1 && _tickets.isEmpty) {
          await load(page: _page - 1);
          return null;
        }
        notifyListeners();
        return null;
      case Ok<bool>(value: false):
        return 'Билет не найден';
      case Err<bool>(:final message):
        return message;
    }
  }
}
