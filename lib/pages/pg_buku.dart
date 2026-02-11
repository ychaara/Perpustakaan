import 'package:flutter/material.dart';
import '../model/buku.dart';
import '../services/sc_buku.dart';

// halaman admin untuk mengelola data buku
class BukuPage extends StatefulWidget {
  const BukuPage({super.key});

  @override
  State<BukuPage> createState() => _BukuPageState();
}

class _BukuPageState extends State<BukuPage> {
  final BukuService bukuService = BukuService();
  List<Buku> bukuList = [];
  List<Buku> filteredBuku = [];
  final TextEditingController searchC = TextEditingController();

  String sortBy = 'stok_habis';

  @override
  void initState() {
    super.initState();
    loadBuku();
  }

  Future<void> loadBuku() async {
    final data = await bukuService.getAllBuku();
    setState(() {
      bukuList = data;
      filteredBuku = data;
    });
  }

  void searchBuku(String keyword) {
    setState(() {
      filteredBuku = bukuList.where((buku) {
        final judul = buku.judul.toLowerCase();
        final pengarang = buku.pengarang.toLowerCase();
        final input = keyword.toLowerCase();

        return judul.contains(input) || pengarang.contains(input);
      }).toList();
    });
  }

  void applySorting() {
    if (sortBy == 'stok_habis') {
      bukuList.sort((a, b) => a.stok.compareTo(b.stok));
    } else if (sortBy == 'stok_asc') {
      bukuList.sort((a, b) => a.stok.compareTo(b.stok));
    } else if (sortBy == 'stok_desc') {
      bukuList.sort((a, b) => b.stok.compareTo(a.stok));
    } else if (sortBy == 'az') {
      bukuList.sort((a, b) => a.judul.compareTo(b.judul));
    } else if (sortBy == 'za') {
      bukuList.sort((a, b) => b.judul.compareTo(a.judul));
    } else if (sortBy == 'pengarang') {
      bukuList.sort((a, b) => a.pengarang.compareTo(b.pengarang));
    }
  }

  void showForm({Buku? buku}) {
    final judulC = TextEditingController(text: buku?.judul ?? '');
    final pengarangC = TextEditingController(text: buku?.pengarang ?? '');
    final stokC = TextEditingController(
      text: buku != null ? buku.stok.toString() : '',
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(buku == null ? 'Tambah Buku' : 'Edit Buku'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: judulC,
              decoration: const InputDecoration(labelText: 'Judul Buku'),
            ),
            TextField(
              controller: pengarangC,
              decoration: const InputDecoration(labelText: 'Pengarang'),
            ),
            TextField(
              controller: stokC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (judulC.text.isEmpty ||
                  pengarangC.text.isEmpty ||
                  stokC.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Semua field wajib diisi'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }

              final newBuku = Buku(
                id: buku?.id,
                judul: judulC.text,
                pengarang: pengarangC.text,
                stok: int.tryParse(stokC.text) ?? 0,
              );
              if (buku == null) {
                await bukuService.insertBuku(newBuku);
              } else {
                await bukuService.updateBuku(newBuku);
              }
              Navigator.pop(context);
              loadBuku();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: const Text('Yakin ingin menghapus buku ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await bukuService.deleteBuku(id);
              loadBuku();
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Buku', style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFFC10000),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchC,
              onChanged: searchBuku,
              decoration: InputDecoration(
                hintText: 'Cari judul, pengarang, stok...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredBuku.isEmpty
                ? const Center(child: Text('Buku belum tersedia'))
                : ListView.builder(
                    itemCount: filteredBuku.length,
                    itemBuilder: (_, i) {
                      final buku = filteredBuku[i];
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
                                  color: Color(0xFFFFE5E5),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.book,
                                  color: Color(0xFFC10000),
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 12),
                              // TEXT
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      buku.judul,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Pengarang: ${buku.pengarang}",
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.inventory_2, size: 16),
                                        const SizedBox(width: 4),
                                        Text("Stok: ${buku.stok}"),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () => showForm(buku: buku),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => confirmDelete(buku.id!),
                                  ),
                                ],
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
