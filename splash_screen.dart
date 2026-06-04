import 'package:flutter/material.dart';
import '../supabase_config.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() { super.initState(); _redirect(); }

  Future<void> _redirect() async {
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    final session = supabase.auth.currentSession;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => session != null ? const HomeScreen() : const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.primary,
    body: const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.menu_book, size: 80, color: Colors.white),
      SizedBox(height: 16),
      Text('Campus Book Club', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
      SizedBox(height: 32),
      CircularProgressIndicator(color: Colors.white),
    ])),
  );
}
