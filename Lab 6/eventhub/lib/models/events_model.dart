import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../data/event.dart';
import '../data/event_repository.dart';
import '../data/page_result.dart';
import '../data/result.dart';

class EventsModel extends ChangeNotifier {
  EventsModel(this._repository);

  final EventRepository _repository;
  List<Event> _events = [];
  bool _isLoading = false;
  String? _error;
  int _page = 1;
  int _total = 0;
  String _search = '';
  int _requestSequence = 0;

  static const pageSize = 20;

  UnmodifiableListView<Event> get events => UnmodifiableListView(_events);
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get page => _page;
  int get total => _total;
  int get pageCount => _total == 0 ? 1 : (_total + pageSize - 1) ~/ pageSize;
  String get search => _search;
  Event? byId(int id) {
    for (final event in _events) {
      if (event.id == id) return event;
    }
    return null;
  }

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
      case Ok<PageResult<Event>>(value: final resultPage):
        _events = resultPage.items;
        _page = resultPage.page;
        _total = resultPage.total;
      case Err<PageResult<Event>>(:final message):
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

  Future<String?> add(Event draft) async {
    switch (await _repository.create(draft)) {
      case Ok<Event>(:final value):
        if (_search.isNotEmpty || _page > 1 || _events.length >= pageSize) {
          await load(page: 1);
          return null;
        }
        _events = [..._events, value];
        _total++;
        notifyListeners();
        return null;
      case Err<Event>(:final message):
        return message;
    }
  }

  Future<String?> update(Event event) async {
    switch (await _repository.update(event)) {
      case Ok<Event>(:final value):
        if (_search.isNotEmpty) {
          await load();
          return null;
        }
        final index = _events.indexWhere((item) => item.id == value.id);
        if (index < 0) return 'Событие не найдено';
        _events = [..._events]..[index] = value;
        notifyListeners();
        return null;
      case Err<Event>(:final message):
        return message;
    }
  }

  Future<String?> delete(int id) async {
    switch (await _repository.delete(id)) {
      case Ok<bool>(value: true):
        _events = _events.where((event) => event.id != id).toList();
        _total = _total > 0 ? _total - 1 : 0;
        if (_page > 1 && _events.isEmpty) {
          await load(page: _page - 1);
          return null;
        }
        notifyListeners();
        return null;
      case Ok<bool>(value: false):
        return 'Событие не найдено';
      case Err<bool>(:final message):
        return message;
    }
  }
}
