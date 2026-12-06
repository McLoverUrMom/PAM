import 'package:eventhub/models/saved_events_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saved events are read-only and notify on actual changes', () {
    final model = SavedEventsModel();
    addTearDown(model.dispose);
    var notifications = 0;
    model.addListener(() => notifications++);

    model.save(1);
    model.save(1);
    expect(model.eventIds, [1]);
    expect(model.contains(1), isTrue);
    expect(() => model.eventIds.add(2), throwsUnsupportedError);
    expect(notifications, 1);

    model.remove(2);
    model.remove(1);
    expect(model.eventIds, isEmpty);
    expect(notifications, 2);
  });
}
