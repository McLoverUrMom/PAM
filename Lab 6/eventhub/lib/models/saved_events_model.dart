import 'dart:collection';

import 'package:flutter/foundation.dart';

/// Сохранённые события, общие для экранов приложения в течение одного запуска.
class SavedEventsModel extends ChangeNotifier {
  final List<int> _eventIds = [];

  UnmodifiableListView<int> get eventIds => UnmodifiableListView(_eventIds);

  bool contains(int eventId) => _eventIds.contains(eventId);

  void save(int eventId) {
    if (contains(eventId)) return;
    _eventIds.add(eventId);
    notifyListeners();
  }

  void remove(int eventId) {
    if (!_eventIds.remove(eventId)) return;
    notifyListeners();
  }

  void clear() {
    if (_eventIds.isEmpty) return;
    _eventIds.clear();
    notifyListeners();
  }
}
