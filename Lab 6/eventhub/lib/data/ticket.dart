class Ticket {
  const Ticket({
    required this.id,
    required this.eventId,
    required this.quantity,
    this.eventTitle,
    this.eventDateLabel,
    this.eventPrice,
  });

  final int id;
  final int eventId;
  final int quantity;
  final String? eventTitle;
  final String? eventDateLabel;
  final int? eventPrice;

  Ticket copyWith({int? id}) => Ticket(
    id: id ?? this.id,
    eventId: eventId,
    quantity: quantity,
    eventTitle: eventTitle,
    eventDateLabel: eventDateLabel,
    eventPrice: eventPrice,
  );
}
