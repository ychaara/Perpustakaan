import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/sc_transaksi.dart';

// halaman user untuk mengembalikan buku yang dipinjam
class KembalikanBukuPage extends StatefulWidget {
  final int userId;
  const KembalikanBukuPage({super.key, required this.userId});

  @override
  State<KembalikanBukuPage> createState() => _KembalikanBukuPageState();
}

class _KembalikanBukuPageState extends State<KembalikanBukuPage> {
  List<Map<String, dynamic>> transaksi = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final db = await DatabaseHelper.instance.database;
    final data = await db.rawQuery(
      '''
      SELECT transaksi.id, buku.judul, buku.id AS buku_id
      FROM transaksi
      JOIN buku ON transaksi.buku_id = buku.id
      WHERE transaksi.user_id = ? AND transaksi.status = 'dipinjam'
    ''',
      [widget.userId],
    );

    setState(() => transaksi = data);
  }

  void kembalikan(int trxId, int bukuId) async {
    final result = await TransaksiService().kembalikanDenganDenda(
      trxId,
      bukuId,
    );

    int denda = result['denda'];
    int telat = result['telat'];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Info Pengembalian'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Telat: $telat hari'),
            const SizedBox(height: 8),
            Text(
              'Total Denda: Rp $denda',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: denda > 0 ? Colors.red : Colors.green,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              loadData(); // 🔥 reload data setelah OK
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _headerInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFC10000).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: const [
          Icon(Icons.info_outline, color: Color(0xFFC10000)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Silakan kembalikan buku yang telah dipinjam. '
              'Denda akan dihitung otomatis jika terlambat.',
              style: TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void confirmKembalikan(int trxId, int bukuId, String judul) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: Text('Yakin ingin mengembalikan buku "$judul"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              kembalikan(trxId, bukuId);
            },
            child: const Text('Kembalikan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kembalikan Buku',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Color(0xFFC10000),
      ),
      body: transaksi.isEmpty
          ? Column(
              children: [
                _headerInfo(),
                const SizedBox(height: 40),
                const Icon(Icons.book_outlined, size: 80, color: Colors.grey),
                const SizedBox(height: 12),
                const Text(
                  'Tidak ada buku yang sedang dipinjam',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            )
          : Column(
              children: [
                _headerInfo(),
                Expanded(
                  child: Expanded(
                    child: ListView.builder(
                      itemCount: transaksi.length,
                      itemBuilder: (_, i) {
                        final t = transaksi[i];

                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                // ICON BUKU
                                Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFC10000,
                                    ).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.menu_book,
                                    color: Color(0xFFC10000),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                // JUDUL
                                Expanded(
                                  child: Text(
                                    t['judul'] ?? '-',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),

                                // TOMBOL KEMBALIKAN
                                ElevatedButton(
                                  onPressed: () => confirmKembalikan(
                                    t['id'],
                                    t['buku_id'],
                                    t['judul'],
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFC10000),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                  ),
                                  child: const Text(
                                    'Kembalikan',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
