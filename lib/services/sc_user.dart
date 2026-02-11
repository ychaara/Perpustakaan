import '../database/database_helper.dart';
import '../model/user.dart';

class UserService {
  Future<List<User>> getAllUser() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'users',
      where: 'is_admin = ?',
      whereArgs: [0],
    );

    return result.map((e) => User.fromMap(e)).toList();
  }

  Future<void> insertUser(User user) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('users', user.toMap());
  }

  Future<User> getUserById(int id) async {
  final db = await DatabaseHelper.instance.database;
  final result =
      await db.query('users', where: 'id = ?', whereArgs: [id]);
  return User.fromMap(result.first);
}

  Future<void> updateUser(User user) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> updateStatus(int id, int status) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      'users',
      {'is_active': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteUser(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }
}
