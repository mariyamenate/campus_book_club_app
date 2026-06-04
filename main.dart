import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme_manager.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://bwfhrpybblwgjudgcpqw.supabase.co',
    anonKey: 'sb_publishable_bWDYkne2zi6N89Mk-fCp_w_x9rYWnRe',
  );

  runApp(const CampusBookClubApp());
}

class CampusBookClubApp extends StatelessWidget {
  const CampusBookClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    // AnimatedBuilder listens to themeManager automatically and handles the rebuild
    return AnimatedBuilder(
      animation: themeManager,
      builder: (context, _) {
        return MaterialApp(
          title: 'Campus Book Club',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6C5CE7),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6C5CE7),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: themeManager.themeMode, // Re-evaluates instantly on click
          home: const SplashScreen(),
        );
      },
    );
  }
}