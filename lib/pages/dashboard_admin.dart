import 'package:flutter/material.dart';
import 'package:perpustakaan_latihan_ukk/pages/setting.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pg_buku.dart';
import 'data_user.dart';
import 'sign_in.dart';
import 'data_pinjam.dart';
import 'kelola_event.dart';

class DashboardAdmin extends StatelessWidget {
  const DashboardAdmin({super.key});

Future<void> logout(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear(); 

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => SignInPage()),
    (route) => false,
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: AppBar(
          backgroundColor: const Color(0xFFC10000),
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
          ),
          title: const Text(
            'Dashboard Admin',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () 
                => logout(context),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _menuCard(
              context,
              icon: Icons.book,
              title: 'Kelola Buku',
              color: Color(0xFFC10000),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BukuPage()),
              ),
            ),
            _menuCard(
              context,
              icon: Icons.people,
              title: 'Kelola Anggota',
              color: Color(0XFFC10000).withOpacity(0.8),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KelolaAnggotaPage()),
              ),
            ),
            _menuCard(
              context,
              icon: Icons.assignment,
              title: 'Data Peminjaman',
              color: Color(0xFFC10000).withOpacity(0.6),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DataPeminjamanPage()),
              ),
            ),
            _menuCard(
              context,
              icon: Icons.event,
              title: 'Kelola Event',
              color: Color(0xFFC10000).withOpacity(0.4),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KelolaEventPage()),
              ),
            ),
            _menuCard(
              context,
              icon: Icons.settings,
              title: 'Pengaturan',
              color: Color(0xFFC10000).withOpacity(0.2),
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingAdmin()),
                );
                if (result == true) {
                  // kalau perlu refresh data dashboard
                  // loadData();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Card(
          elevation: 6,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            height: 100, // memanjang ke bawah
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  color ?? Colors.red.shade300,
                  (color ?? Colors.red.shade300).withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 20),
                Icon(icon, size: 50, color: Colors.white),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
