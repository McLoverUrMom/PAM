import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../data/event.dart';
import '../data/event_repository.dart';
import '../data/result.dart';

class EventsModel extends ChangeNotifier {
  EventsModel(this._repository);

  final EventRepository _repository;
  List<Event> _events = [];
  bool _isLoading = false;
  String? _error;

  UnmodifiableListView<Event> get events => UnmodifiableListView(_events);
  bool get isLoading => _isLoading;
  String? get error => _error;
  Event? byId(int id) {
    for (final event in _events) {
      if (event.id == id) return event;
    }
    return null;
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repository.getAll();
    switch (result) {
      case Ok<List<Event>>(:final value):
        _events = value;
      case Err<List<Event>>(:final message):
        _error = message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> add(Event draft) async {
    switch (await _repository.create(draft)) {
      case Ok<Event>(:final value):
        _events = [..._events, value];
        notifyListeners();
        return null;
      case Err<Event>(:final message):
        return message;
    }
  }

  Future<String?> update(Event event) async {
    switch (await _repository.update(event)) {
      case Ok<Event>(:final value):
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
        notifyListeners();
        return null;
      case Ok<bool>(value: false):
        return 'Событие не найдено';
      case Err<bool>(:final message):
        return message;
    }
  }
}
