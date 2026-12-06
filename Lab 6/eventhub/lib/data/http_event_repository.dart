import 'event.dart';
import 'event_repository.dart';
import 'http_crud_repository.dart';
import 'result.dart';

class HttpEventRepository extends HttpCrudRepository<Event>
    implements EventRepository {
  HttpEventRepository({
    required super.baseUrl,
    required super.tokens,
    super.client,
  }) : super(
         path: '/events',
         fromJson: _eventFromJson,
         toJson: _eventToJson,
       );

  @override
  Future<Result<Event>> update(Event event) => updateById(event, event.id);
}

Event _eventFromJson(Map<String, dynamic> json) => Event(
  id: json['id'] as int,
  title: json['title'] as String,
  category: json['category'] as String,
  venue: json['venue'] as String,
  dateLabel: json['dateLabel'] as String,
  price: json['price'] as int,
  description: json['description'] as String,
  posterFileId: json['posterFileId'] as int?,
);

Map<String, Object?> _eventToJson(Event event) => {
  'title': event.title,
  'category': event.category,
  'venue': event.venue,
  'dateLabel': event.dateLabel,
  'price': event.price,
  'description': event.description,
  'posterFileId': event.posterFileId,
};
