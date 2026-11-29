class Ticket {
  const Ticket({
    required this.id,
    required this.eventId,
    required this.quantity,
  });

  final int id;
  final int eventId;
  final int quantity;

  Ticket copyWith({int? id}) =>
      Ticket(id: id ?? this.id, eventId: eventId, quantity: quantity);
}
