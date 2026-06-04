import 'package:flutter/material.dart';
import '../models/club.dart';
import '../services/clubs_service.dart';
import 'chat_screen.dart';
import 'events_screen.dart';

class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});
  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  List<Club> _clubs = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadClubs(); }

  Future<void> _loadClubs() async {
    final clubs = await ClubsService.getClubs();
    if (mounted) setState(() { _clubs = clubs; _loading = false; });
  }

  void _showCreateClub() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Create Club'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Club Name', border: OutlineInputBorder())),
        const SizedBox(height: 8),
        TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          await ClubsService.createClub(name: nameCtrl.text, description: descCtrl.text);
          if (!ctx.mounted) return;
          Navigator.pop(ctx); _loadClubs();
        }, child: const Text('Create')),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Clubs'),
      centerTitle: true,
      // Note: Kept empty globally because 'widget.club' belongs to individual items below
      actions: const [],
    ),
    floatingActionButton: FloatingActionButton(onPressed: _showCreateClub, child: const Icon(Icons.add)),
    body: _loading ? const Center(child: CircularProgressIndicator())
        : _clubs.isEmpty ? const Center(child: Text('No clubs yet. Create one!'))
        : ListView.builder(padding: const EdgeInsets.all(16), itemCount: _clubs.length, itemBuilder: (ctx, i) {
      final club = _clubs[i];
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.groups)),
          title: Text(club.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(club.description ?? 'No description'),
          // We replace the single chevron icon with trailing buttons for explicit Navigation choices!
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.event_outlined),
                tooltip: 'Events',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventsScreen(
                      clubId: club.id,
                      clubName: club.name,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chat_outlined),
                tooltip: 'Chat',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(club: club),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }),
  );
}