import '../supabase_config.dart';
import '../models/book.dart';

class ReadingListService {
  // Add or update book status
  static Future<void> updateStatus({
    required String bookId,
    required String status,
  }) async {
    final userId = supabase.auth.currentUser!.id;

    await supabase.from('reading_list').upsert({
      'user_id': userId,
      'book_id': bookId,
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id, book_id');
  }

  // Get status of a specific book for current user
  static Future<String?> getBookStatus(String bookId) async {
    final userId = supabase.auth.currentUser!.id;

    final data = await supabase
        .from('reading_list')
        .select('status')
        .match({'user_id': userId, 'book_id': bookId})
        .maybeSingle();

    return data?['status'];
  }

  // Get all books by status for current user
  static Future<List<Map<String, dynamic>>> getMyBooks(String status) async {
    final userId = supabase.auth.currentUser!.id;

    final data = await supabase
        .from('reading_list')
        .select('*, books(*)')
        .match({'user_id': userId, 'status': status})
        .order('updated_at', ascending: false);

    return (data as List).cast<Map<String, dynamic>>();
  }

  // Remove book from reading list
  static Future<void> removeBook(String bookId) async {
    final userId = supabase.auth.currentUser!.id;
    await supabase.from('reading_list').delete().match({
      'user_id': userId,
      'book_id': bookId,
    });
  }

  // Get counts for profile
  static Future<Map<String, int>> getCounts() async {
    final userId = supabase.auth.currentUser!.id;

    final data = await supabase
        .from('reading_list')
        .select('status')
        .eq('user_id', userId);

    int wantToRead = 0;
    int reading = 0;
    int read = 0;

    for (final item in (data as List)) {
      if (item['status'] == 'want_to_read') wantToRead++;
      if (item['status'] == 'reading') reading++;
      if (item['status'] == 'read') read++;
    }

    return {
      'want_to_read': wantToRead,
      'reading': reading,
      'read': read,
    };
  }
}