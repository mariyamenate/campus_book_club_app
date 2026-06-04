import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_config.dart';
import '../models/message.dart';

class ChatService {
  static Future<List<Message>> getMessages(String clubId) async {
    final data = await supabase
        .from('messages')
        .select('*, profiles(name)')
        .eq('club_id', clubId)
        .order('created_at', ascending: true);
    return (data as List).map((item) => Message.fromMap(item)).toList();
  }

  static Future<void> sendMessage({
    required String clubId,
    required String content,
  }) async {
    await supabase.from('messages').insert({
      'club_id': clubId,
      'user_id': supabase.auth.currentUser!.id,
      'content': content,
    });
  }

  static RealtimeChannel subscribeToMessages({
    required String clubId,
    required Function(Message) onNewMessage,
  }) {
    return supabase
        .channel('messages:$clubId')
        .onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'club_id',
        value: clubId,
      ),
      callback: (payload) {
        onNewMessage(Message.fromMap(payload.newRecord));
      },
    )
        .subscribe();
  }
}