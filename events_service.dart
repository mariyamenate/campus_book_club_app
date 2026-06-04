import '../supabase_config.dart';

class EventsService {
  static Future<List<Map<String, dynamic>>> getClubEvents(
      String clubId) async {
    try {
      final data = await supabase
          .from('events')
          .select('*, profiles(name)')
          .eq('club_id', clubId)
          .order('event_date', ascending: true);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error getting events: $e');
      return [];
    }
  }

  static Future<void> createEvent({
    required String clubId,
    required String title,
    required String description,
    required DateTime eventDate,
  }) async {
    await supabase.from('events').insert({
      'club_id': clubId,
      'title': title,
      'description': description,
      'event_date': eventDate.toIso8601String(),
      'created_by': supabase.auth.currentUser!.id,
    });
  }

  static Future<void> deleteEvent(String eventId) async {
    await supabase.from('events').delete().eq('id', eventId);
  }

  static Future<List<Map<String, dynamic>>> getUpcomingEvents() async {
    try {
      final data = await supabase
          .from('events')
          .select('*, clubs(name)')
          .gte('event_date', DateTime.now().toIso8601String())
          .order('event_date', ascending: true)
          .limit(10);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }
}