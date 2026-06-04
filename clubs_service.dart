import '../supabase_config.dart';
import '../models/club.dart';

class ClubsService {
  static Future<List<Club>> getClubs() async {
    final data = await supabase.from('clubs').select().order('created_at', ascending: false);
    return (data as List).map((item) => Club.fromMap(item)).toList();
  }

  static Future<void> createClub({required String name, String? description}) async {
    final clubData = await supabase.from('clubs').insert({'name': name, 'description': description, 'created_by': supabase.auth.currentUser!.id}).select().single();
    await supabase.from('club_members').insert({'club_id': clubData['id'], 'user_id': supabase.auth.currentUser!.id});
  }

  static Future<void> joinClub(String clubId) async {
    await supabase.from('club_members').insert({'club_id': clubId, 'user_id': supabase.auth.currentUser!.id});
  }

  static Future<bool> isMember(String clubId) async {
    final data = await supabase.from('club_members').select().match({'club_id': clubId, 'user_id': supabase.auth.currentUser!.id}).maybeSingle();
    return data != null;
  }
}
