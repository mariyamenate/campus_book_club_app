import '../supabase_config.dart';
import '../models/book.dart';

class BooksService {
  // Get all books
  static Future<List<Book>> getBooks() async {
    try {
      final data = await supabase
          .from('books')
          .select()
          .order('created_at', ascending: false);

      final books = (data as List).map((item) => Book.fromMap(item)).toList();

      // Debug print to check pdf urls
      for (var book in books) {
        print('Book: ${book.title} | PDF: ${book.pdfUrl}');
      }

      return books;
    } catch (e) {
      print('Error loading books: $e');
      return [];
    }
  }

  // Add a book
  static Future<void> addBook({
    required String title,
    required String author,
    required String genre,
    String? description,
    String? coverUrl,
    String? pdfUrl,
  }) async {
    try {
      await supabase.from('books').insert({
        'title': title,
        'author': author,
        'genre': genre,
        'description': description,
        'cover_url': coverUrl,
        'pdf_url': pdfUrl,
        'added_by': supabase.auth.currentUser!.id,
      });
      print('Book added successfully: $title');
    } catch (e) {
      print('Error adding book: $e');
      rethrow;
    }
  }

  // Search books by title
  static Future<List<Book>> searchBooks(String query) async {
    try {
      final data = await supabase
          .from('books')
          .select()
          .ilike('title', '%$query%')
          .order('title', ascending: true);

      return (data as List).map((item) => Book.fromMap(item)).toList();
    } catch (e) {
      print('Error searching books: $e');
      return [];
    }
  }

  // Search books by genre
  static Future<List<Book>> getBooksByGenre(String genre) async {
    try {
      final data = await supabase
          .from('books')
          .select()
          .ilike('genre', '%$genre%')
          .order('title', ascending: true);

      return (data as List).map((item) => Book.fromMap(item)).toList();
    } catch (e) {
      print('Error getting books by genre: $e');
      return [];
    }
  }

  // Get books that have PDF
  static Future<List<Book>> getBooksWithPdf() async {
    try {
      final data = await supabase
          .from('books')
          .select()
          .not('pdf_url', 'is', null)
          .order('title', ascending: true);

      return (data as List).map((item) => Book.fromMap(item)).toList();
    } catch (e) {
      print('Error getting books with pdf: $e');
      return [];
    }
  }

  // Update pdf url for a book
  static Future<void> updatePdfUrl({
    required String bookId,
    required String pdfUrl,
  }) async {
    try {
      await supabase
          .from('books')
          .update({'pdf_url': pdfUrl})
          .eq('id', bookId);
      print('PDF URL updated for book: $bookId');
    } catch (e) {
      print('Error updating pdf url: $e');
      rethrow;
    }
  }

  // Delete a book
  static Future<void> deleteBook(String bookId) async {
    try {
      await supabase.from('books').delete().eq('id', bookId);
      print('Book deleted: $bookId');
    } catch (e) {
      print('Error deleting book: $e');
      rethrow;
    }
  }
}