import 'package:flutter/material.dart';
import '../database/database_helper.dart';

// halaman user untuk melihat riwayat peminjaman buku
class RiwayatPage extends StatefulWidget {
  final int userId;
  const RiwayatPage({super.key, required this.userId});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<Map<String, dynamic>> data = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final db = await DatabaseHelper.instance.database;
    final res = await db.rawQuery(
      '''
      SELECT buku.judul, transaksi.tanggal_pinjam, transaksi.status
      FROM transaksi
      JOIN buku ON transaksi.buku_id = buku.id
      WHERE transaksi.user_id = ?
      ORDER BY transaksi.id DESC
    ''',
      [widget.userId],
    );

    setState(() => data = res);
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey),
        const SizedBox(width: 8),
        Text("$title : ", style: const TextStyle(fontWeight: FontWeight.w500)),
        Expanded(
          child: Text(value, style: const TextStyle(color: Colors.black54)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Peminjaman',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Color(0xFFC10000),
      ),
      body: data.isEmpty
          ? const Center(
              child: Text(
                'Belum ada riwayat peminjaman',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: data.length,
              itemBuilder: (_, i) {
                final r = data[i];

                Color statusColor;
                switch (r['status'].toString().toLowerCase()) {
                  case 'dipinjam':
                    statusColor = Color(0xFF3498DB); // biru
                    break;
                  case 'dikembalikan':
                    statusColor = Color(0xFF2ECC71); // hijau
                    break;
                  case 'terlambat':
                    statusColor = Color(0xFFE74C3C); // merah
                    break;
                  default:
                    statusColor = Colors.grey;
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent, // hilangkan garis
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),

                      collapsedBackgroundColor: Colors.white,
                      backgroundColor: Colors.grey.shade50,

                      leading: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.menu_book, color: statusColor),
                      ),

                      title: Text(
                        r['judul'] ?? '-',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      subtitle: Text(
                        "Dipinjam: ${r['tanggal_pinjam'] ?? '-'}",
                        style: const TextStyle(color: Colors.grey),
                      ),

                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: statusColor),
                        ),
                        child: Text(
                          r['status'] ?? '-',
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      children: [
                        const Divider(),

                        _detailRow(
                          Icons.timer,
                          "Lama Pinjam",
                          "${r['lama_pinjam'] ?? 0} hari",
                        ),

                        const SizedBox(height: 6),

                        _detailRow(
                          Icons.event_available,
                          "Tanggal Kembali",
                          r['tanggal_kembali'] ?? '-',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
