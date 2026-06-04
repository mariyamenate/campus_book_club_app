import '../supabase_config.dart';

class ReviewsService {
  // Fetches all book reviews with the reviewer's profile name linked
  static Future<List<Map<String, dynamic>>> getBookReviews(String bookId) async {
    try {
      final data = await supabase
          .from('reviews')
          .select('*, profiles(name)')
          .eq('book_id', bookId)
          .order('created_at', ascending: false);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error getting reviews: $e');
      return [];
    }
  }

  // UPDATED METHOD: Uses standard .insert() to guarantee storage
  // without encountering 'onConflict' structure mismatches
  static Future<void> addReview({
    required String bookId,
    required int rating,
    required String comment,
  }) async {
    try {
      await supabase.from('reviews').insert({
        'book_id': bookId,
        'user_id': supabase.auth.currentUser!.id,
        'rating': rating,
        'comment': comment,
      });
    } catch (e) {
      print('Error writing review row data: $e');
      rethrow; // Passes error framework logic back up to the UI if necessary
    }
  }

  // Calculates the average rating of a book dynamically
  static Future<double> getAverageRating(String bookId) async {
    try {
      final data = await supabase
          .from('reviews')
          .select('rating')
          .eq('book_id', bookId);
      if ((data as List).isEmpty) return 0.0;
      final total = data.fold<int>(
          0, (sum, item) => sum + (item['rating'] as int));
      return total / data.length;
    } catch (e) {
      return 0.0;
    }
  }

  // Fetches the specific review left by the currently logged-in student
  static Future<Map<String, dynamic>?> getUserReview(String bookId) async {
    try {
      return await supabase
          .from('reviews')
          .select()
          .eq('book_id', bookId)
          .eq('user_id', supabase.auth.currentUser!.id)
          .maybeSingle();
    } catch (e) {
      return null;
    }
  }

  // Deletes an existing review from the database table
  static Future<void> deleteReview(String reviewId) async {
    await supabase.from('reviews').delete().eq('id', reviewId);
  }
}