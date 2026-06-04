import '../supabase_config.dart';

class DiscussionsService {
  static Future<List<Map<String, dynamic>>> getBookDiscussions(
      String bookId) async {
    try {
      final data = await supabase
          .from('discussions')
          .select('*, profiles(name)')
          .eq('book_id', bookId)
          .order('created_at', ascending: false);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  static Future<void> addComment({
    required String bookId,
    required String comment,
  }) async {
    await supabase.from('discussions').insert({
      'book_id': bookId,
      'user_id': supabase.auth.currentUser!.id,
      'comment': comment,
    });
  }

  static Future<void> deleteComment(String commentId) async {
    await supabase.from('discussions').delete().eq('id', commentId);
  }
}