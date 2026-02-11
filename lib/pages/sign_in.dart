import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth.dart';
import '../model/user.dart';
import 'dashboard_admin.dart';
import 'dashboard_user.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final usernameC = TextEditingController();
  final passwordC = TextEditingController();
  final AuthService authService = AuthService();
  bool _obscrureText = true;

  void login() async {
    final username = usernameC.text.trim();
    final password = passwordC.text.trim();

    if (username.isEmpty && password.isEmpty) {
      showSnack('Username dan password tidak boleh kosong', Colors.orange);
      return;
    }
    if (username.isEmpty) {
      showSnack('Username tidak boleh kosong', Colors.orange);
      return;
    }
    if (password.isEmpty) {
      showSnack('Password tidak boleh kosong', Colors.orange);
      return;
    }
    User? user = await authService.login(username, password);
    if (!mounted) return;
    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_login', true);
      await prefs.setInt('user_id', user.id!);
      await prefs.setInt('is_admin', user.isAdmin);

      showSnack('Login berhasil', Colors.green);

      Future.delayed(const Duration(milliseconds: 800), () {
        if (user.isAdmin == 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DashboardAdmin()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  DashboardUser(userId: user.id!, namaUser: user.nama),
            ),
          );
        }
      });
    } else {
      showSnack('Username atau password salah', Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Login Perpustakaan',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(
              image: AssetImage('assets/icon_perpus.png'),
              width: 200,
              height: 200,
            ),
            SizedBox(height: 15),
            TextField(
              controller: usernameC,
              decoration: InputDecoration(
                labelText: 'Username',
                labelStyle: const TextStyle(color: Color(0xFFC10000)),
                prefixIcon: const Icon(Icons.person, color: Color(0xFFDEDEDE)),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFC10000)),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFC10000),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordC,
              obscureText: _obscrureText,
              decoration: InputDecoration(
                labelText: 'Password',
                labelStyle: const TextStyle(color: Color(0xFFC10000)),
                prefixIcon: const Icon(Icons.lock, color: Color(0xFFDEDEDE)),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscrureText ? Icons.visibility_off : Icons.visibility,
                    color: Color(0xFFDEDEDE),
                  ),
                  onPressed: () {
                    setState(() {
                      _obscrureText = !_obscrureText;
                    });
                  },
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFC10000)),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFC10000),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFC10000),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: login,
                child: const Text(
                  'LOGIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
