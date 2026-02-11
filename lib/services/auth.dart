import '../database/database_helper.dart';
import '../model/user.dart';

class AuthService {
  // ===== REGISTER (dipakai admin) =====
  Future<void> register({
    required String nis,
    required String nama,
    required String username,
    required String password,
  }) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert('users', {
      'nis': nis,
      'nama': nama,
      'username': username,
      'password': password,
      'is_admin': 0, // user biasa
    });
  }

  // ===== LOGIN =====
  Future<User?> login(String username, String password) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }
}
