class Event {
  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.venue,
    required this.dateLabel,
    required this.price,
    required this.description,
  });

  final int id;
  final String title;
  final String category;
  final String venue;
  final String dateLabel;
  final int price;
  final String description;

  Event copyWith({int? id, String? title}) => Event(
    id: id ?? this.id,
    title: title ?? this.title,
    category: category,
    venue: venue,
    dateLabel: dateLabel,
    price: price,
    description: description,
  );
}
