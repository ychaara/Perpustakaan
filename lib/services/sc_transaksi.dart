import '../database/database_helper.dart';
import '../services/sc_setting.dart';

class TransaksiService {
  // ================= PINJAM BUKU =================
  Future<bool> pinjamBuku({required int userId, required int bukuId}) async {
    final db = await DatabaseHelper.instance.database;

    // ambil setting
    final setting = await SettingService().getSetting();
    final maxPinjam = setting['max_pinjam'];

    // hitung pinjaman aktif user
    final totalAktif = await getTotalPinjamanAktif(userId);

    // CEK BATAS
    if (totalAktif >= maxPinjam) {
      return false; // ❌ ditolak
    }

    final tanggalPinjam = DateTime.now().toIso8601String().substring(0, 10);

    // INSERT TRANSAKSI
    await db.insert('transaksi', {
      'user_id': userId,
      'buku_id': bukuId,
      'tanggal_pinjam': tanggalPinjam,
      'tanggal_kembali': null,
      'status': 'dipinjam',
      'denda': 0,
    });

    // KURANGI STOK
    await db.rawUpdate('UPDATE buku SET stok = stok - 1 WHERE id = ?', [
      bukuId,
    ]);

    return true; // ✔ sukses
  }

  // ================= TOTAL PINJAMAN AKTIF =================
  Future<int> getTotalPinjamanAktif(int userId) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) as total
      FROM transaksi
      WHERE user_id = ? AND status = 'dipinjam'
      ''',
      [userId],
    );

    return result.first['total'] as int;
  }

  // ================= ADMIN =================
  Future<List<Map<String, dynamic>>> getAllTransaksi() async {
    final db = await DatabaseHelper.instance.database;

    return await db.rawQuery('''
      SELECT t.id,
             u.nama AS nama_user,
             b.judul AS judul_buku,
             t.tanggal_pinjam,
             t.tanggal_kembali,
             t.status
      FROM transaksi t
      JOIN users u ON t.user_id = u.id
      JOIN buku b ON t.buku_id = b.id
      ORDER BY t.id DESC
    ''');
  }

  Future<void> updateStatus(int transaksiId, int bukuId) async {
    final db = await DatabaseHelper.instance.database;

    final now = DateTime.now().toIso8601String().substring(0, 10);

    await db.update(
      'transaksi',
      {
        'status': 'dikembalikan',
        'tanggal_kembali': now,
      },
      where: 'id = ?',
      whereArgs: [transaksiId],
    );

    // balikin stok buku
    await db.rawUpdate('UPDATE buku SET stok = stok + 1 WHERE id = ?', [
      bukuId,
    ]);
  }

  Future<Map<String, dynamic>> hitungDenda(int transaksiId) async {
    final db = await DatabaseHelper.instance.database;
    final setting = await SettingService().getSetting();

    final lamaPinjam = setting['lama_pinjam'];
    final dendaPerHari = setting['denda_per_hari'];

    final data = await db.rawQuery(
      '''
    SELECT tanggal_pinjam
    FROM transaksi
    WHERE id = ?
  ''',
      [transaksiId],
    );

    if (data.isEmpty) {
      return {'telat': 0, 'denda': 0};
    }

    final tanggalPinjam = DateTime.parse(
      data.first['tanggal_pinjam'].toString(),
    );

    final batasKembali = tanggalPinjam.add(Duration(days: lamaPinjam));
    final sekarang = DateTime.now();

    int telat = sekarang.difference(batasKembali).inDays;
    if (telat < 0) telat = 0;

    int totalDenda = (telat * dendaPerHari).toInt();

    return {'telat': telat, 'denda': totalDenda};
  }

  Future<Map<String, dynamic>> kembalikanDenganDenda(
    int transaksiId,
    int bukuId,
  ) async {
    final db = await DatabaseHelper.instance.database;

    final dendaData = await hitungDenda(transaksiId);

    final tanggalKembali = DateTime.now().toIso8601String().substring(0, 10);

    await db.update(
      'transaksi',
      {
        'status': 'dikembalikan',
        'tanggal_kembali': tanggalKembali,
        'denda': dendaData['denda'],
      },
      where: 'id = ?',
      whereArgs: [transaksiId],
    );

    await db.rawUpdate('UPDATE buku SET stok = stok + 1 WHERE id = ?', [
      bukuId,
    ]);

    return dendaData;
  }

  Future<bool> isTerlambat(int transaksiId) async {
  final data = await hitungDenda(transaksiId);
  return data['telat'] > 0;
}

  Future<List<Map<String, dynamic>>> getTransaksiByStatus(String status) async {
    final db = await DatabaseHelper.instance.database;

    return await db.rawQuery(
      '''
    SELECT transaksi.*, buku.judul AS judul_buku, users.nama AS nama_user
    FROM transaksi
    JOIN buku ON transaksi.buku_id = buku.id
    JOIN users ON transaksi.user_id = users.id
    WHERE transaksi.status = ?
    ORDER BY transaksi.id DESC
  ''',
      [status],
    );
  }
}
