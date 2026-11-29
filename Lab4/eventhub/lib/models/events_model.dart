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
}
