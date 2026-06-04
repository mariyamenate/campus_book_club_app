import '../supabase_config.dart';

class NotificationsService {
  static Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      final data = await supabase
          .from('notifications')
          .select()
          .eq('user_id', supabase.auth.currentUser!.id)
          .order('created_at', ascending: false);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  static Future<int> getUnreadCount() async {
    try {
      final data = await supabase
          .from('notifications')
          .select()
          .eq('user_id', supabase.auth.currentUser!.id)
          .eq('is_read', false);
      return (data as List).length;
    } catch (e) {
      return 0;
    }
  }

  static Future<void> markAllAsRead() async {
    await supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', supabase.auth.currentUser!.id);
  }

  static Future<void> markAsRead(String notificationId) async {
    await supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  static Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
  }) async {
    await supabase.from('notifications').insert({
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type,
    });
  }
}