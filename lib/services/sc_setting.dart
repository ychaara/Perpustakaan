import '../database/database_helper.dart';

class SettingService {
  Future<Map<String, dynamic>> getSetting() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query('setting', limit: 1);

    // 🔥 JIKA TABEL KOSONG → INSERT DEFAULT
    if (result.isEmpty) {
      await db.insert('setting', {
        'id': 1,
        'lama_pinjam': 7,
        'max_pinjam': 3,
        'denda_per_hari': 1000,
        'blokir_user': 0,
      });

      final newResult = await db.query('setting', limit: 1);
      return newResult.first;
    }
    return result.first;
  }

  Future<void> updateSetting({
    required int lamaPinjam,
    required int maxPinjam,
    required int dendaPerHari,
    required int blokir_user,
  }) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      'setting',
      {
        'lama_pinjam': lamaPinjam,
        'max_pinjam': maxPinjam,
        'denda_per_hari': dendaPerHari,
        'blokir_user': blokir_user,
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }
}
