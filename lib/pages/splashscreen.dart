import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../services/sc_user.dart';
import '../model/user.dart';
import 'sign_in.dart';
import 'dashboard_admin.dart';
import 'dashboard_user.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    initApp();
  }

  Future<void> initApp() async {
    // pastikan database siap
    await DatabaseHelper.instance.database;

    // delay biar splash keliatan
    await Future.delayed(const Duration(seconds: 2));

    final prefs = await SharedPreferences.getInstance();

    final isLogin = prefs.getBool('is_login') ?? false;
    final userId = prefs.getInt('user_id');
    final isAdmin = prefs.getInt('is_admin') ?? 0;

    if (!mounted) return;

    // === SUDAH LOGIN ===
    if (isLogin && userId != null) {
      if (isAdmin == 1) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardAdmin()),
        );
      } else {
        // ambil nama user
        final userService = UserService();
        final User user = await userService.getUserById(userId);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DashboardUser(
              userId: user.id!,
              namaUser: user.nama,
            ),
          ),
        );
      }
    } 
    // === BELUM LOGIN ===
    else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignInPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(
              image: AssetImage('assets/icon_perpus.png'),
              width: 180,
            ),
            SizedBox(height: 15),
            Text(
              'Perpustakaan Digital',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Color(0xFFC10000),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
