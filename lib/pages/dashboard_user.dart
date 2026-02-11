import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/buku.dart';
import '../model/event.dart';
import '../services/sc_buku.dart';
import '../services/sc_event.dart';
import '../services/sc_transaksi.dart';
import '../services/sc_setting.dart';
import 'pinjam_buku.dart';
import 'kembalikan_buku.dart';
import 'riwayat_pinjam.dart';
import 'sign_in.dart';

class DashboardUser extends StatefulWidget {
  final int userId;
  final String namaUser;

  const DashboardUser({
    super.key,
    required this.userId,
    required this.namaUser,
  });

  @override
  State<DashboardUser> createState() => _DashboardUserState();
}

class _DashboardUserState extends State<DashboardUser> {
  final BukuService bukuService = BukuService();
  final EventService eventService = EventService();

  List<Buku> bukuTerbaru = [];
  List<Buku> rekomendasi = [];
  List<Event> events = [];

  bool isLoading = true;

  int totalDipinjam = 0;
  final SettingService settingService = SettingService();
  int maxPinjam = 3; // default

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => SignInPage()),
      (route) => false,
    );
  }

  Future<void> loadData() async {
    bukuTerbaru = await bukuService.getBukuTerbaru();
    rekomendasi = await bukuService.getRekomendasi();
    events = await eventService.getAllEvent();

    totalDipinjam = await TransaksiService().getTotalPinjamanAktif(
      widget.userId,
    );

    final setting = await settingService.getSetting();
    maxPinjam = setting['max_pinjam'];

    setState(() => isLoading = false);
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
          title: const Text('Dashboard'),
          centerTitle: true,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => logout(context),
            ),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Wellcome ${widget.namaUser}!',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Menu',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _menuIcon(
                        icon: Icons.book,
                        label: 'Pinjam Buku',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PinjamBukuPage(userId: widget.userId),
                          ),
                        ),
                      ),
                      _menuIcon(
                        icon: Icons.assignment_return,
                        label: 'Kembalikan Buku',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                KembalikanBukuPage(userId: widget.userId),
                          ),
                        ),
                      ),
                      _menuIcon(
                        icon: Icons.history,
                        label: 'Riwayat Peminjaman',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RiwayatPage(userId: widget.userId),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  /// ===== EVENT =====
                  _sectionTitle('Event'),
                  events.isEmpty
                      ? _emptyBox(
                          icon: Icons.event_busy,
                          text: 'Belum ada event',
                        )
                      : SizedBox(
                          height: 140,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: events.length,
                            itemBuilder: (_, i) => _eventCard(events[i].judul),
                          ),
                        ),
                  const SizedBox(height: 24),
                  /// ===== BUKU TERBARU =====
                  _sectionTitle('Buku Terbaru'),
                  bukuTerbaru.isEmpty
                      ? _emptyBox(
                          icon: Icons.book_outlined,
                          text: 'Belum ada buku terbaru',
                        )
                      : _horizontalBookList(bukuTerbaru),
                  const SizedBox(height: 24),
                  /// ===== REKOMENDASI =====
                  _sectionTitle('Rekomendasi Untuk Kamu'),
                  rekomendasi.isEmpty
                      ? _emptyBox(
                          icon: Icons.menu_book,
                          text: 'Belum ada rekomendasi buku',
                        )
                      : _horizontalBookList(rekomendasi),
                ],
              ),
            ),
    );
  }

  Widget _menuIcon({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(1),
      child: Container(
        width: 125,
        height: 100,  
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: const Color(0xFFDEDEDE),
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _horizontalBookList(List<Buku> list) {
    return SizedBox(
      height: 170,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: list.length,
        itemBuilder: (_, i) {
          final b = list[i];
          return Container(
            width: 120,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: const Color(0xFFDEDEDE),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    // height: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEEEE),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: Color.fromARGB(255, 211, 211, 211)),
                    ),
                    child: const Icon(Icons.book, size: 50),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  b.judul,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _eventCard(String title) {
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFDEDEDE),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/event.png',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
              ),
            ),
          ),
          Positioned(
            left: 12,
            bottom: 12,
            right: 12,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _emptyBox({required IconData icon, required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: const Color(0xFFDEDEDE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: const Color(0xFFC10000)),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
