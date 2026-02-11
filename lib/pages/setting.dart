import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/sc_setting.dart';
import '../database/export_database.dart';

class SettingAdmin extends StatefulWidget {
  const SettingAdmin({super.key});

  @override
  State<SettingAdmin> createState() => _SettingAdminState();
}

class _SettingAdminState extends State<SettingAdmin> {
  final SettingService settingService = SettingService();

  final TextEditingController lamaC = TextEditingController();
  final TextEditingController maxC = TextEditingController();
  final TextEditingController dendaC = TextEditingController();

  bool isLoading = true;
  bool blokirUser = false;

  final rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    loadSetting();
  }

  Future<void> loadSetting() async {
    try {
      final data = await settingService.getSetting();

      lamaC.text = data['lama_pinjam'].toString();
      maxC.text = data['max_pinjam'].toString();
      dendaC.text = rupiahFormatter.format(data['denda_per_hari']);
      blokirUser = data['blokir_user'] == 1;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal load setting: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  void simpan() async {
    try {
      final dendaClean = dendaC.text
          .replaceAll('Rp', '')
          .replaceAll('.', '')
          .replaceAll(' ', '');

      if (lamaC.text.isEmpty || maxC.text.isEmpty || dendaClean.isEmpty) {
        _showSnack('Semua field wajib diisi', Colors.red);
        return;
      }

      await settingService.updateSetting(
        lamaPinjam: int.parse(lamaC.text),
        maxPinjam: int.parse(maxC.text),
        dendaPerHari: int.parse(dendaClean),
        blokir_user: blokirUser ? 1 : 0,
      );

      if (!mounted) return;

      _showSnack('Setting berhasil disimpan', Colors.green);

      Future.delayed(const Duration(milliseconds: 800), () {
        Navigator.pop(context, true);
      });
    } catch (e) {
      if (!mounted) return;
      _showSnack('Gagal menyimpan setting', Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.clearSnackBars();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFC10000),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.rule, color: Color(0xFFC10000)),
                              SizedBox(width: 8),
                              Text(
                                "Aturan Peminjaman",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _input(
                            controller: lamaC,
                            label: 'Lama Peminjaman (hari)',
                          ),
                          const SizedBox(height: 10),
                          _input(
                            controller: maxC,
                            label: 'Maksimal Buku Dipinjam',
                          ),
                          const SizedBox(height: 10),
                          _input(
                            controller: dendaC,
                            label: 'Denda per Hari',
                            prefix: 'Rp ',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: SwitchListTile(
                      title: const Text(
                        'Blokir Semua User',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text(
                        'Jika aktif, semua user tidak bisa login & pinjam buku',
                      ),
                      value: blokirUser,
                      activeColor: const Color(0xFFC10000),
                      onChanged: (v) {
                        setState(() {
                          blokirUser = v;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC10000),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: simpan,
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: const Text(
                        'SIMPAN SETTING',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DebugDatabasePage(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE53935), Color(0xFFC10000)],
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.storage, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              "Lihat Database",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    String? prefix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefix,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
