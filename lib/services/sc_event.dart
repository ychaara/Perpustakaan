import '../database/database_helper.dart';
import '../model/event.dart';

class EventService {
  Future<List<Event>> getAllEvent() async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.query('event', orderBy: 'id DESC');
    return result.map((e) => Event.fromMap(e)).toList();
  }

  Future<void> insertEvent(Event event) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('event', event.toMap());
  }

  Future<void> updateEvent(Event event) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'event',
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  Future<void> deleteEvent(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete(
      'event',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
