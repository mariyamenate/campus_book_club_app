import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/reading_list_service.dart';

class ReadingListScreen extends StatefulWidget {
  const ReadingListScreen({super.key});

  @override
  State<ReadingListScreen> createState() => _ReadingListScreenState();
}

class _ReadingListScreenState extends State<ReadingListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _wantToRead = [];
  List<Map<String, dynamic>> _reading = [];
  List<Map<String, dynamic>> _read = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    final wantToRead = await ReadingListService.getMyBooks('want_to_read');
    final reading = await ReadingListService.getMyBooks('reading');
    final read = await ReadingListService.getMyBooks('read');

    if (mounted) {
      setState(() {
        _wantToRead = wantToRead;
        _reading = reading;
        _read = read;
        _loading = false;
      });
    }
  }

  Widget _buildBookList(List<Map<String, dynamic>> items, String status) {
    final theme = Theme.of(context);

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book_outlined, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              status == 'want_to_read'
                  ? 'No books in your want to read list'
                  : status == 'reading'
                  ? 'You are not reading any book right now'
                  : 'You have not finished any book yet',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.outline),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final bookData = items[i]['books'] as Map<String, dynamic>;
          final book = Book.fromMap(bookData);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  book.title[0],
                  style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
                ),
              ),
              title: Text(
                book.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${book.author ?? "Unknown"} • ${book.genre ?? ""}'),
              trailing: PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'remove') {
                    await ReadingListService.removeBook(book.id);
                  } else {
                    await ReadingListService.updateStatus(
                      bookId: book.id,
                      status: value,
                    );
                  }
                  _loadAll();
                },
                itemBuilder: (ctx) => [
                  if (status != 'want_to_read')
                    const PopupMenuItem(
                      value: 'want_to_read',
                      child: Row(children: [
                        Icon(Icons.bookmark_outline),
                        SizedBox(width: 8),
                        Text('Want to Read'),
                      ]),
                    ),
                  if (status != 'reading')
                    const PopupMenuItem(
                      value: 'reading',
                      child: Row(children: [
                        Icon(Icons.menu_book_outlined),
                        SizedBox(width: 8),
                        Text('Reading'),
                      ]),
                    ),
                  if (status != 'read')
                    const PopupMenuItem(
                      value: 'read',
                      child: Row(children: [
                        Icon(Icons.check_circle_outline),
                        SizedBox(width: 8),
                        Text('Mark as Read'),
                      ]),
                    ),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Row(children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Remove', style: TextStyle(color: Colors.red)),
                    ]),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reading List'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true, // Allows items to spread out without crashing layout boundaries
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bookmark_outline, size: 14),
                  const SizedBox(width: 4),
                  Text('Want (${_wantToRead.length})', style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.menu_book_outlined, size: 14),
                  const SizedBox(width: 4),
                  Text('Reading (${_reading.length})', style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline, size: 14),
                  const SizedBox(width: 4),
                  Text('Read (${_read.length})', style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
        controller: _tabController,
        children: [
          _buildBookList(_wantToRead, 'want_to_read'),
          _buildBookList(_reading, 'reading'),
          _buildBookList(_read, 'read'),
        ],
      ),
    );
  }
}