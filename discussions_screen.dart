import 'package:flutter/material.dart';
import '../services/discussions_service.dart';
import '../services/auth_service.dart';

class DiscussionsScreen extends StatefulWidget {
  final String bookId;
  final String bookTitle;

  const DiscussionsScreen({
    super.key,
    required this.bookId,
    required this.bookTitle,
  });

  @override
  State<DiscussionsScreen> createState() => _DiscussionsScreenState();
}

class _DiscussionsScreenState extends State<DiscussionsScreen> {
  List<Map<String, dynamic>> _comments = [];
  bool _loading = true;
  final _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    final comments =
    await DiscussionsService.getBookDiscussions(widget.bookId);
    if (mounted) {
      setState(() {
        _comments = comments;
        _loading = false;
      });
    }
  }

  Future<void> _addComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    _commentCtrl.clear();
    await DiscussionsService.addComment(
      bookId: widget.bookId,
      comment: text,
    );
    _loadComments();
  }

  @override
  Widget build(BuildContext context) {
    final myId = AuthService.currentUser?.id;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.bookTitle),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Expanded(
            child: _comments.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(Icons.forum_outlined,
                      size: 64,
                      color: theme.colorScheme.outline),
                  const SizedBox(height: 16),
                  const Text('No comments yet'),
                  const SizedBox(height: 8),
                  const Text(
                    'Start the discussion!',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _comments.length,
              itemBuilder: (ctx, i) {
                final comment = _comments[i];
                final isMe = comment['user_id'] == myId;

                return Card(
                  margin:
                  const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                          children: [
                            Row(children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: theme
                                    .colorScheme
                                    .primaryContainer,
                                child: Text(
                                  (comment['profiles']
                                  ?['name'] ??
                                      'U')[0]
                                      .toUpperCase(),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                comment['profiles']
                                ?['name'] ??
                                    'Unknown',
                                style: const TextStyle(
                                    fontWeight:
                                    FontWeight.bold),
                              ),
                            ]),
                            if (isMe)
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                  size: 18,
                                ),
                                onPressed: () async {
                                  await DiscussionsService
                                      .deleteComment(
                                      comment['id']);
                                  _loadComments();
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(comment['comment']),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                  top: BorderSide(color: theme.dividerColor)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Write a comment...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    onSubmitted: (_) => _addComment(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _addComment,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}