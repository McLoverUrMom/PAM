class Event {
  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.venue,
    required this.dateLabel,
    required this.price,
    required this.description,
    this.posterFileId,
  });

  final int id;
  final String title;
  final String category;
  final String venue;
  final String dateLabel;
  final int price;
  final String description;
  final int? posterFileId;

  Event copyWith({int? id, String? title, int? posterFileId}) => Event(
    id: id ?? this.id,
    title: title ?? this.title,
    category: category,
    venue: venue,
    dateLabel: dateLabel,
    price: price,
    description: description,
    posterFileId: posterFileId ?? this.posterFileId,
  );
}
