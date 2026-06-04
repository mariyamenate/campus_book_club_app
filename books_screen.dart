import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';
import '../models/book.dart';
import '../services/auth_service.dart';
import '../services/books_service.dart';
import '../services/reading_list_service.dart';
import 'pdf_viewer_screen.dart';
import 'reviews_screen.dart';
import 'discussions_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  List<Book> _books = [];
  bool _loading = true;
  bool _isAdmin = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final books = await BooksService.getBooks();
      final isAdmin = await AuthService.isAdmin();
      if (mounted) {
        setState(() {
          _books = books;
          _isAdmin = isAdmin;
          _loading = false;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _launchExternalBook(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch link configuration';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cannot open this resource link directly: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddBook() {
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final genreCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final pdfUrlCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Book'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  prefixIcon: Icon(Icons.book_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: authorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Author',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: genreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Genre',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description_outlined),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: pdfUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Document URL (PDF or EPUB)',
                  prefixIcon: Icon(Icons.link),
                  border: OutlineInputBorder(),
                  hintText: 'https://...',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) return;
              await BooksService.addBook(
                title: titleCtrl.text.trim(),
                author: authorCtrl.text.trim(),
                genre: genreCtrl.text.trim(),
                description: descCtrl.text.trim(),
                pdfUrl: pdfUrlCtrl.text.trim().isEmpty
                    ? null
                    : pdfUrlCtrl.text.trim(),
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              _loadData();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _openBook(Book book) {
    final String url = book.pdfUrl ?? '';
    final bool hasFile = url.isNotEmpty;
    final bool isEpub = url.toLowerCase().endsWith('.epub');
    final bool isPdf = url.toLowerCase().endsWith('.pdf');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(book.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isPdf ? Icons.picture_as_pdf : (isEpub ? Icons.menu_book : Icons.book_outlined),
                size: 64,
                color: isPdf ? Colors.red : (isEpub ? Colors.blue : Colors.grey),
              ),
              const SizedBox(height: 12),
              Text(
                'by ${book.author ?? "Unknown"} • ${book.genre ?? "General"}',
                style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
              ),
              const Divider(height: 24),
              Text(
                book.description ?? 'No description layout data provided for this book configuration.',
                textAlign: TextAlign.start,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hasFile ? Colors.green.shade50 : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: hasFile ? Colors.green.shade200 : Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: hasFile ? Colors.green : Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasFile
                            ? 'Digital ${isEpub ? "EPUB" : "PDF"} asset successfully loaded from server.'
                            : 'No digital view file has been linked to this record database row yet.',
                        style: TextStyle(color: hasFile ? Colors.green.shade900 : Colors.orange.shade900, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          if (hasFile)
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                if (isPdf) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfViewerScreen(
                        pdfUrl: url,
                        bookTitle: book.title,
                      ),
                    ),
                  );
                } else {
                  _launchExternalBook(url);
                }
              },
              icon: Icon(isPdf ? Icons.chrome_reader_mode : Icons.open_in_new),
              label: Text(isPdf ? 'Read PDF Now' : 'Open EPUB Link'),
            )
          else
            FilledButton.icon(
              onPressed: () async {
                await ReadingListService.updateStatus(
                  bookId: book.id,
                  status: 'want_to_read',
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${book.title} added to Want to Read!'),
                    backgroundColor: Colors.orange,
                  ),
                );
              },
              icon: const Icon(Icons.bookmark_add),
              label: const Text('Want to Read'),
            ),
        ],
      ),
    );
  }

  String _getBadgeText(Book book) {
    if (book.pdfUrl == null || book.pdfUrl!.isEmpty) return 'No file yet';
    if (book.pdfUrl!.toLowerCase().endsWith('.epub')) return 'EPUB Format';
    return 'PDF Available';
  }

  Color _getBadgeColor(Book book) {
    if (book.pdfUrl == null || book.pdfUrl!.isEmpty) return Colors.grey;
    if (book.pdfUrl!.toLowerCase().endsWith('.epub')) {
      return Colors.blue.shade700;
    }
    return Colors.green.shade700;
  }

  Color _getBadgeBgColor(Book book) {
    if (book.pdfUrl == null || book.pdfUrl!.isEmpty) {
      return Colors.grey.shade200;
    }
    if (book.pdfUrl!.toLowerCase().endsWith('.epub')) {
      return Colors.blue.shade100;
    }
    return Colors.green.shade100;
  }

  IconData _getLeadingIcon(Book book) {
    if (book.pdfUrl == null || book.pdfUrl!.isEmpty) return Icons.book;
    if (book.pdfUrl!.toLowerCase().endsWith('.epub')) return Icons.menu_book;
    return Icons.picture_as_pdf;
  }

  Color _getLeadingColor(Book book) {
    if (book.pdfUrl == null || book.pdfUrl!.isEmpty) return Colors.grey;
    if (book.pdfUrl!.toLowerCase().endsWith('.epub')) return Colors.blue;
    return Colors.red;
  }

  Color _getLeadingBgColor(Book book) {
    if (book.pdfUrl == null || book.pdfUrl!.isEmpty) {
      return Colors.grey.shade100;
    }
    if (book.pdfUrl!.toLowerCase().endsWith('.epub')) {
      return Colors.blue.shade100;
    }
    return Colors.red.shade100;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Book Club Library'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      floatingActionButton: _isAdmin
          ? FloatingActionButton(
        onPressed: _showAddBook,
        child: const Icon(Icons.add),
      )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loadData,
              child: const Text('Try Again'),
            ),
          ],
        ),
      )
          : _books.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book_outlined, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            const Text('No books available yet'),
            const SizedBox(height: 8),
            const Text(
              'Admin accounts can provision books using the action button.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadData,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _books.length,
          itemBuilder: (ctx, i) {
            final book = _books[i];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                onTap: () => _openBook(book),
                leading: CircleAvatar(
                  backgroundColor: _getLeadingBgColor(book),
                  child: Icon(
                    _getLeadingIcon(book),
                    color: _getLeadingColor(book),
                  ),
                ),
                title: Text(
                  book.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${book.author ?? "Unknown"} • ${book.genre ?? ""}'),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getBadgeBgColor(book),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getBadgeText(book),
                        style: TextStyle(
                          fontSize: 11,
                          color: _getBadgeColor(book),
                        ),
                      ),
                    ),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  icon: const Icon(Icons.bookmark_add_outlined),
                  tooltip: 'Add to reading list',
                  onSelected: (value) async {
                    if (value == 'reviews') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReviewsScreen(
                            bookId: book.id,
                            bookTitle: book.title,
                          ),
                        ),
                      );
                      return;
                    }
                    if (value == 'discuss') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DiscussionsScreen(
                            bookId: book.id,
                            bookTitle: book.title,
                          ),
                        ),
                      );
                      return;
                    }

                    // Handles reading list statuses ('want_to_read', 'reading', 'finished')
                    await ReadingListService.updateStatus(
                      bookId: book.id,
                      status: value,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${book.title} updated in reading list!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  itemBuilder: (ctx) => const [
                    PopupMenuItem(
                      value: 'want_to_read',
                      child: Row(children: [
                        Icon(Icons.bookmark_outline, color: Colors.orange),
                        SizedBox(width: 8),
                        Text('Want to Read'),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'reading',
                      child: Row(children: [
                        Icon(Icons.menu_book, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Currently Reading'),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'finished',
                      child: Row(children: [
                        Icon(Icons.check_circle_outline, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Mark as Finished'),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'reviews',
                      child: Row(children: [
                        Icon(Icons.star_outline, color: Colors.amber),
                        SizedBox(width: 8),
                        Text('Reviews'),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'discuss',
                      child: Row(children: [
                        Icon(Icons.forum_outlined, color: Colors.purple),
                        SizedBox(width: 8),
                        Text('Discuss'),
                      ]),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}