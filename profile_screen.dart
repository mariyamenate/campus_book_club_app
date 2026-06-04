import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../supabase_config.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profile;

  @override
  void initState() { super.initState(); _loadProfile(); }

  Future<void> _loadProfile() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    final data = await supabase.from('profiles').select().eq('id', user.id).maybeSingle();
    if (mounted) setState(() => _profile = data);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), centerTitle: true),
      body: _profile == null ? const Center(child: CircularProgressIndicator())
        : Padding(padding: const EdgeInsets.all(24), child: Column(children: [
            CircleAvatar(radius: 50, backgroundColor: theme.colorScheme.primaryContainer,
              child: Text((_profile!['name'] ?? 'U')[0].toUpperCase(), style: TextStyle(fontSize: 40, color: theme.colorScheme.onPrimaryContainer))),
            const SizedBox(height: 16),
            Text(_profile!['name'] ?? 'Student', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            Text(AuthService.currentUser?.email ?? '', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 24),
            ListTile(leading: const Icon(Icons.school), title: const Text('University'), subtitle: Text(_profile!['university'] ?? 'Not set')),
            ListTile(leading: const Icon(Icons.category), title: const Text('Department'), subtitle: Text(_profile!['department'] ?? 'Not set')),
            const SizedBox(height: 32),
            OutlinedButton.icon(onPressed: _logout, icon: const Icon(Icons.logout), label: const Text('Logout')),
          ])),
    );
  }
}
