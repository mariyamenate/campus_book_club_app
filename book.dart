class Book {
  final String id;
  final String title;
  final String? author;
  final String? coverUrl;
  final String? genre;
  final String? description;
  final String? pdfUrl;

  Book({
    required this.id,
    required this.title,
    this.author,
    this.coverUrl,
    this.genre,
    this.description,
    this.pdfUrl,
  });

  factory Book.fromMap(Map<String, dynamic> map) {
    String? authorValue;
    if (map['author'] is List) {
      authorValue = (map['author'] as List).join(', ');
    } else {
      authorValue = map['author']?.toString();
    }

    return Book(
      id: map['id'].toString(),
      title: map['title'],
      author: authorValue,
      coverUrl: map['cover_url'],
      genre: map['genre'],
      description: map['description'],
      pdfUrl: map['pdf_url'],
    );
  }
}