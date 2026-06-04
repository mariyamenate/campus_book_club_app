import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_config.dart';
import '../models/profile.dart';

class AuthService {
  // Secret admin key
  static const String adminKey = 'ADMIN2024';

  // Register new user
  static Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
    required String university,
    required String department,
    String role = 'student',
    bool isAdmin = false,
  }) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
    );

    if (response.user != null) {
      await supabase.from('profiles').insert({
        'id': response.user!.id,
        'name': name,
        'university': university,
        'department': department,
        'role': role,
        'is_admin': isAdmin,
      });
    }

    return response;
  }

  // Login
  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Logout
  static Future<void> logout() async => await supabase.auth.signOut();

  // Get current user
  static User? get currentUser => supabase.auth.currentUser;

  // Check if logged in
  static bool get isLoggedIn => currentUser != null;

  // Check if current user is admin
  static Future<bool> isAdmin() async {
    final user = currentUser;
    if (user == null) return false;

    final data = await supabase
        .from('profiles')
        .select('is_admin, role')
        .eq('id', user.id)
        .maybeSingle();

    return data?['is_admin'] == true || data?['role'] == 'admin';
  }

  // Get full profile
  static Future<Profile?> getProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final data = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) return null;
    return Profile.fromMap(data);
  }

  // Validate admin key
  static bool validateAdminKey(String key) {
    return key.trim() == adminKey;
  }
}