import 'package:flutter/material.dart';
import '../model/buku.dart';
import '../services/sc_buku.dart';
import '../services/sc_transaksi.dart';
import '../services/sc_setting.dart';

class PinjamBukuPage extends StatefulWidget {
  final int userId;
  const PinjamBukuPage({super.key, required this.userId});

  @override
  State<PinjamBukuPage> createState() => _PinjamBukuPageState();
}

class _PinjamBukuPageState extends State<PinjamBukuPage> {
  final BukuService bukuService = BukuService();
  final TransaksiService transaksiService = TransaksiService();
  final SettingService settingService = SettingService();

  final TextEditingController searchC = TextEditingController();

  List<Buku> allBuku = [];
  List<Buku> bukuList = [];

  String sortBy = 'az';
  bool isLoading = true;

  int totalDipinjam = 0;
  int maxPinjam = 3;
  int lamaPinjam = 7;
  int dendaPerHari = 1000;

  @override
  void initState() {
    super.initState();
    loadBuku();
    loadCounter();
    loadSetting();
  }

  Future<void> loadCounter() async {
    final count = await transaksiService.getTotalPinjamanAktif(widget.userId);
    setState(() {
      totalDipinjam = count;
    });
  }

  Future<void> loadBuku() async {
    final data = await bukuService.getAllBuku();
    allBuku = data;
    applyFilter();
    setState(() => isLoading = false);
  }

  Future<void> loadSetting() async {
    final s = await settingService.getSetting();
    setState(() {
      maxPinjam = s['max_pinjam'];
      lamaPinjam = s['lama_pinjam'];
      dendaPerHari = s['denda_per_hari'];
    });
  }

  void applyFilter() {
    final keyword = searchC.text.toLowerCase();

    bukuList = allBuku.where((b) {
      final judul = b.judul.toLowerCase();
      final pengarang = b.pengarang.toLowerCase();
      final stok = b.stok.toString();
      final id = b.id.toString();

      return judul.contains(keyword) ||
          pengarang.contains(keyword) ||
          stok.contains(keyword) ||
          id.contains(keyword);
    }).toList();

    // default rapi: judul A-Z
    bukuList.sort((a, b) => a.judul.compareTo(b.judul));

    setState(() {});
  }

  void pinjam(Buku buku) async {
    bool sukses = await transaksiService.pinjamBuku(
      userId: widget.userId,
      bukuId: buku.id!,
    );

    if (!mounted) return;

    if (!sukses) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Batas peminjaman sudah penuh!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Buku berhasil dipinjam'),
        backgroundColor: Colors.green,
      ),
    );

    await loadCounter();
    loadBuku();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pinjam Buku', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Color(0xFFC10000),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  color: Color(0xFFC10000).withOpacity(0.1),
                  child: Text(
                    'Buku dipinjam: $totalDipinjam / $maxPinjam',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: totalDipinjam >= maxPinjam
                          ? Colors.red
                          : Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextField(
                    controller: searchC,
                    onChanged: (_) => applyFilter(),
                    decoration: InputDecoration(
                      hintText: 'Cari judul, pengarang, stok...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: searchC.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                searchC.clear();
                                applyFilter();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: bukuList.isEmpty
                      ? const Center(child: Text('Buku belum tersedia'))
                      : ListView.builder(
                          itemCount: bukuList.length,
                          itemBuilder: (_, i) {
                            final buku = bukuList[i];
                            final stokHabis = buku.stok == 0;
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
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            buku.judul,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "Pengarang: ${buku.pengarang}",
                                            style: const TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            "Stok: ${buku.stok}",
                                            style: TextStyle(
                                              color: stokHabis
                                                  ? Colors.red
                                                  : Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed:
                                          (totalDipinjam >= maxPinjam ||
                                              stokHabis)
                                          ? null
                                          : () => pinjam(buku),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: stokHabis
                                            ? Colors.grey
                                            : const Color(0xFFC10000),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                      ),
                                      child: Text(
                                        stokHabis ? 'Habis' : 'Pinjam',
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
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
    );
  }
}
