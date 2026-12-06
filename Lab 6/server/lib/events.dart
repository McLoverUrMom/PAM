import 'dart:math';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

import 'auth.dart';
import 'db.dart';
import 'errors.dart';

Map<String, Object?> _toJson(Row row) => {
      'id': row['id'],
      'title': row['title'],
      'category': row['category'],
      'venue': row['venue'],
      'dateLabel': row['date_label'],
      'price': row['price'],
      'description': row['description'],
      'posterFileId': row['poster_file_id'],
      'createdAt': row['created_at'],
    };

Row? _find(int userId, String? idParam) {
  final id = int.tryParse(idParam ?? '');
  if (id == null) return null;
  final rows = db.select(
    'SELECT * FROM events WHERE id = ? AND user_id = ?',
    [id, userId],
  );
  return rows.isEmpty ? null : rows.first;
}

Map<String, Object?>? _fields(Map<String, dynamic> body) {
  final title = stringField(body, 'title');
  final category = stringField(body, 'category');
  final venue = stringField(body, 'venue');
  final dateLabel = stringField(body, 'dateLabel');
  final description = stringField(body, 'description');
  final price = body['price'];
  if (title == null ||
      category == null ||
      venue == null ||
      dateLabel == null ||
      description == null ||
      price is! int ||
      price < 0) {
    return null;
  }
  return {
    'title': title,
    'category': category,
    'venue': venue,
    'dateLabel': dateLabel,
    'price': price,
    'description': description,
    'posterFileId': body['posterFileId'],
  };
}

bool _validPoster(int userId, Object? posterId) {
  if (posterId == null) return true;
  if (posterId is! int || posterId <= 0) return false;
  return db.select(
    "SELECT id FROM files WHERE id = ? AND user_id = ? AND mime_type IN ('image/png', 'image/jpeg', 'image/webp')",
    [posterId, userId],
  ).isNotEmpty;
}

Future<Response> listEvents(Request request) async {
  final query = request.url.queryParameters;
  final page = max(int.tryParse(query['page'] ?? '') ?? 1, 1);
  final limit = (int.tryParse(query['limit'] ?? '') ?? 20).clamp(1, 100);
  final search = query['search'] ?? '';
  const where =
      'user_id = ? AND (title LIKE ? OR category LIKE ? OR venue LIKE ?)';
  final args = [currentUserId(request), '%$search%', '%$search%', '%$search%'];
  final total = db
      .select('SELECT COUNT(*) AS n FROM events WHERE $where', args)
      .first['n'] as int;
  final rows = db.select(
    'SELECT * FROM events WHERE $where ORDER BY id DESC LIMIT ? OFFSET ?',
    [...args, limit, (page - 1) * limit],
  );
  return jsonResponse({
    'items': rows.map(_toJson).toList(),
    'page': page,
    'limit': limit,
    'total': total,
  });
}

Future<Response> createEvent(Request request) async {
  final body = await readJsonBody(request);
  final fields = body == null ? null : _fields(body);
  if (fields == null ||
      !_validPoster(currentUserId(request), fields['posterFileId'])) {
    return validationError(
        'title, category, venue, dateLabel, description and non-negative integer price are required');
  }
  db.execute(
    'INSERT INTO events (user_id, title, category, venue, date_label, price, description, poster_file_id, created_at) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
    [
      currentUserId(request),
      fields['title'],
      fields['category'],
      fields['venue'],
      fields['dateLabel'],
      fields['price'],
      fields['description'],
      fields['posterFileId'],
      nowIso()
    ],
  );
  return jsonResponse(
      _toJson(_find(currentUserId(request), '${db.lastInsertRowId}')!),
      status: 201);
}

Future<Response> getEvent(Request request) async {
  final row = _find(currentUserId(request), request.params['id']);
  if (row == null) return notFound('Event not found');
  return jsonResponse(_toJson(row));
}

Future<Response> updateEvent(Request request) async {
  final row = _find(currentUserId(request), request.params['id']);
  if (row == null) return notFound('Event not found');
  final body = await readJsonBody(request);
  final fields = body == null ? null : _fields(body);
  if (fields == null ||
      !_validPoster(currentUserId(request), fields['posterFileId'])) {
    return validationError(
        'title, category, venue, dateLabel, description and non-negative integer price are required');
  }
  db.execute(
    'UPDATE events SET title = ?, category = ?, venue = ?, date_label = ?, price = ?, description = ?, poster_file_id = ? '
    'WHERE id = ? AND user_id = ?',
    [
      fields['title'],
      fields['category'],
      fields['venue'],
      fields['dateLabel'],
      fields['price'],
      fields['description'],
      fields['posterFileId'],
      row['id'],
      currentUserId(request)
    ],
  );
  return jsonResponse(_toJson(_find(currentUserId(request), '${row['id']}')!));
}

Future<Response> deleteEvent(Request request) async {
  final row = _find(currentUserId(request), request.params['id']);
  if (row == null) return notFound('Event not found');
  db.execute('DELETE FROM tickets WHERE event_id = ? AND user_id = ?',
      [row['id'], currentUserId(request)]);
  db.execute('DELETE FROM events WHERE id = ? AND user_id = ?',
      [row['id'], currentUserId(request)]);
  return Response(204);
}
