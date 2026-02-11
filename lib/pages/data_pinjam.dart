import 'package:flutter/material.dart';
import '../services/sc_transaksi.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../database/database_helper.dart';

class DataPeminjamanPage extends StatefulWidget {
  const DataPeminjamanPage({super.key});

  @override
  State<DataPeminjamanPage> createState() => _DataPeminjamanPageState();
}

class _DataPeminjamanPageState extends State<DataPeminjamanPage> {
  final TransaksiService transaksiService = TransaksiService();

  final TextEditingController searchC = TextEditingController();

  List<Map<String, dynamic>> allTransaksi = [];
  List<Map<String, dynamic>> filteredTransaksi = [];
  List<Map<String, dynamic>> dipinjam = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final db = await DatabaseHelper.instance.database;
    final data = await db.rawQuery('''
      SELECT 
        transaksi.id,
        transaksi.buku_id,
        transaksi.status,
        transaksi.tanggal_pinjam,
        transaksi.tanggal_kembali,
        users.nama,
        users.nis,
        users.username,
        buku.judul
      FROM transaksi
      JOIN users ON transaksi.user_id = users.id
      JOIN buku ON transaksi.buku_id = buku.id
      ORDER BY transaksi.id DESC
    ''');

    setState(() {
      allTransaksi = data;
      filteredTransaksi = data;
      dipinjam = data;
    });
  }

  Future<void> ubahStatus(int transaksiId, int bukuId) async {
    final result = await transaksiService.kembalikanDenganDenda(
      transaksiId,
      bukuId,
    );
    await loadData();
    if (result['telat'] > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Terlambat ${result['telat']} hari | Denda: Rp ${result['denda']}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buku berhasil dikembalikan'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void applySearch() {
    final keyword = searchC.text.toLowerCase();

    setState(() {
      filteredTransaksi = allTransaksi.where((t) {
        return t['judul'].toString().toLowerCase().contains(keyword) ||
            t['nama'].toString().toLowerCase().contains(keyword) ||
            t['nis'].toString().toLowerCase().contains(keyword) ||
            t['username'].toString().toLowerCase().contains(keyword) ||
            t['status'].toString().toLowerCase().contains(keyword);
      }).toList();
    });
  }

  Future<void> exportPDF(List<Map<String, dynamic>> data, String title) async {
    final pdf = pw.Document();

    final total = data.length;
    final masihDipinjam = data.where((e) => e['status'] == 'dipinjam').length;
    final sudahKembali = total - masihDipinjam;

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Total Data: $total'),
                  pw.Text('Dipinjam: $masihDipinjam'),
                  pw.Text('Dikembalikan: $sudahKembali'),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headers: [
                  'No',
                  'Judul Buku',
                  'Nama',
                  'NIS',
                  'Pinjam',
                  'Kembali',
                  'Status',
                ],
                data: List.generate(data.length, (i) {
                  final t = data[i];
                  final status = t['status'] == 'dipinjam'
                      ? 'Dipinjam'
                      : 'Dikembalikan';
                  return [
                    '${i + 1}',
                    t['judul'],
                    t['nama'],
                    t['nis'],
                    t['tanggal_pinjam'],
                    t['tanggal_kembali'] ?? '-',
                    status,
                  ];
                }),
              ),
              pw.SizedBox(height: 40),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Mengetahui,'),
                    pw.SizedBox(height: 40),
                    pw.Text(
                      'Petugas Perpustakaan',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    await Printing.sharePdf(bytes: await pdf.save(), filename: '$title.pdf');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Data Peminjaman',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFC10000),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchC,
              onChanged: (_) => applySearch(),
              decoration: InputDecoration(
                hintText: 'Cari buku / nama / NIS / status',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredTransaksi.isEmpty
                ? const Center(child: Text('Belum ada data peminjaman'))
                : ListView.builder(
                    itemCount: filteredTransaksi.length,
                    itemBuilder: (_, i) {
                      final t = filteredTransaksi[i];
                      final status = t['status'];
                      final isDipinjam = status == 'dipinjam';
                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: isDipinjam
                                      ? Colors.orange.shade50
                                      : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.swap_horiz,
                                  color: isDipinjam
                                      ? Colors.orange
                                      : Colors.green,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t['judul'],
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Nama: ${t['nama']} • NIS: ${t['nis']}",
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(t['tanggal_pinjam']),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDipinjam
                                            ? Colors.orange.shade100
                                            : Colors.green.shade100,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        status.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isDipinjam
                                              ? Colors.orange
                                              : Colors.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              isDipinjam
                                  ? ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      onPressed: () =>
                                          ubahStatus(t['id'], t['buku_id']),
                                      child: const Text("Kembalikan"),
                                    )
                                  : const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: 28,
                                    ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: dipinjam.isEmpty
                ? null
                : () => exportPDF(dipinjam, 'Laporan Peminjaman Buku'),

            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            label: const Text(
              'Export PDF',
              style: TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC10000),
            ),
          ),
        ),
      ),
    );
  }
}
