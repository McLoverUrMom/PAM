import 'dart:math';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

import 'auth.dart';
import 'db.dart';
import 'errors.dart';

Map<String, Object?> _toJson(Row row) => {
      'id': row['id'],
      'eventId': row['event_id'],
      'quantity': row['quantity'],
      'eventTitle': row['event_title'],
      'eventDateLabel': row['event_date_label'],
      'eventPrice': row['event_price'],
      'createdAt': row['created_at'],
    };

Row? _find(int userId, String? idParam) {
  final id = int.tryParse(idParam ?? '');
  if (id == null) return null;
  final rows = db.select(
    'SELECT tickets.*, events.title AS event_title, '
    'events.date_label AS event_date_label, events.price AS event_price '
    'FROM tickets LEFT JOIN events ON events.id = tickets.event_id '
    'WHERE tickets.id = ? AND tickets.user_id = ?',
    [id, userId],
  );
  return rows.isEmpty ? null : rows.first;
}

bool _ownedEvent(int userId, int eventId) => db.select(
      'SELECT id FROM events WHERE id = ? AND user_id = ?',
      [eventId, userId],
    ).isNotEmpty;

Future<Response> listTickets(Request request) async {
  final query = request.url.queryParameters;
  final page = max(int.tryParse(query['page'] ?? '') ?? 1, 1);
  final limit = (int.tryParse(query['limit'] ?? '') ?? 20).clamp(1, 100);
  final search = query['search'] ?? '';
  const where = 'tickets.user_id = ? AND CAST(tickets.event_id AS TEXT) LIKE ?';
  final args = [currentUserId(request), '%$search%'];
  final total = db
      .select('SELECT COUNT(*) AS n FROM tickets WHERE $where', args)
      .first['n'] as int;
  final rows = db.select(
    'SELECT tickets.*, events.title AS event_title, '
    'events.date_label AS event_date_label, events.price AS event_price '
    'FROM tickets LEFT JOIN events ON events.id = tickets.event_id '
    'WHERE $where ORDER BY tickets.id DESC LIMIT ? OFFSET ?',
    [...args, limit, (page - 1) * limit],
  );
  return jsonResponse({
    'items': rows.map(_toJson).toList(),
    'page': page,
    'limit': limit,
    'total': total,
  });
}

Future<Response> createTicket(Request request) async {
  final body = await readJsonBody(request);
  final eventId = body?['eventId'];
  final quantity = body?['quantity'];
  if (eventId is! int || eventId <= 0 || quantity is! int || quantity <= 0) {
    return validationError(
        'positive integer eventId and quantity are required');
  }
  final userId = currentUserId(request);
  if (!_ownedEvent(userId, eventId)) return notFound('Event not found');
  db.execute(
    'INSERT INTO tickets (user_id, event_id, quantity, created_at) VALUES (?, ?, ?, ?)',
    [userId, eventId, quantity, nowIso()],
  );
  return jsonResponse(_toJson(_find(userId, '${db.lastInsertRowId}')!),
      status: 201);
}

Future<Response> getTicket(Request request) async {
  final row = _find(currentUserId(request), request.params['id']);
  if (row == null) return notFound('Ticket not found');
  return jsonResponse(_toJson(row));
}

Future<Response> updateTicket(Request request) async {
  final row = _find(currentUserId(request), request.params['id']);
  if (row == null) return notFound('Ticket not found');
  final body = await readJsonBody(request);
  final eventId = body?['eventId'];
  final quantity = body?['quantity'];
  if (eventId is! int || eventId <= 0 || quantity is! int || quantity <= 0) {
    return validationError(
        'positive integer eventId and quantity are required');
  }
  final userId = currentUserId(request);
  if (!_ownedEvent(userId, eventId)) return notFound('Event not found');
  db.execute(
    'UPDATE tickets SET event_id = ?, quantity = ? WHERE id = ? AND user_id = ?',
    [eventId, quantity, row['id'], userId],
  );
  return jsonResponse(_toJson(_find(userId, '${row['id']}')!));
}

Future<Response> deleteTicket(Request request) async {
  final row = _find(currentUserId(request), request.params['id']);
  if (row == null) return notFound('Ticket not found');
  db.execute('DELETE FROM tickets WHERE id = ? AND user_id = ?',
      [row['id'], currentUserId(request)]);
  return Response(204);
}
