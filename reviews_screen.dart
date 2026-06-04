import 'package:flutter/material.dart';
import '../services/reviews_service.dart';
import '../services/auth_service.dart';

class ReviewsScreen extends StatefulWidget {
  final String bookId;
  final String bookTitle;

  const ReviewsScreen({
    super.key,
    required this.bookId,
    required this.bookTitle,
  });

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  List<Map<String, dynamic>> _reviews = [];
  bool _loading = true;
  double _avgRating = 0.0;
  int _userRating = 0;
  final _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    final reviews = await ReviewsService.getBookReviews(widget.bookId);
    final avg = await ReviewsService.getAverageRating(widget.bookId);
    final userReview = await ReviewsService.getUserReview(widget.bookId);
    if (mounted) {
      setState(() {
        _reviews = reviews;
        _avgRating = avg;
        _userRating = userReview?['rating'] ?? 0;
        if (userReview != null) {
          _commentCtrl.text = userReview['comment'] ?? '';
        }
        _loading = false;
      });
    }
  }

  Future<void> _submitReview() async {
    if (_userRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a star rating first')),
      );
      return;
    }
    await ReviewsService.addReview(
      bookId: widget.bookId,
      rating: _userRating,
      comment: _commentCtrl.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Review submitted successfully!'),
        backgroundColor: Colors.green,
      ),
    );
    _loadReviews();
  }

  Widget _buildStars(int rating,
      {double size = 20, bool interactive = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return GestureDetector(
          onTap: interactive
              ? () => setState(() => _userRating = i + 1)
              : null,
          child: Icon(
            i < rating ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: size,
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final myId = AuthService.currentUser?.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.bookTitle),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Average rating header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.primaryContainer,
            child: Column(
              children: [
                Text(
                  _avgRating.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                _buildStars(_avgRating.round(), size: 28),
                const SizedBox(height: 4),
                Text(
                  '${_reviews.length} reviews',
                  style: TextStyle(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),

          // Write review section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: theme.dividerColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Review',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  const Text('Rating: '),
                  _buildStars(_userRating,
                      interactive: true, size: 32),
                ]),
                const SizedBox(height: 8),
                TextField(
                  controller: _commentCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Write your review...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submitReview,
                    icon: const Icon(Icons.rate_review),
                    label: const Text('Submit Review'),
                  ),
                ),
              ],
            ),
          ),

          // Reviews list
          Expanded(
            child: _reviews.isEmpty
                ? const Center(
                child: Text('No reviews yet. Be the first!'))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reviews.length,
              itemBuilder: (ctx, i) {
                final review = _reviews[i];
                final isMyReview =
                    review['user_id'] == myId;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Row(children: [
                              CircleAvatar(
                                radius: 16,
                                child: Text(
                                  (review['profiles']
                                  ?['name'] ??
                                      'U')[0],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                review['profiles']
                                ?['name'] ??
                                    'Unknown',
                                style: const TextStyle(
                                    fontWeight:
                                    FontWeight.bold),
                              ),
                            ]),
                            Row(children: [
                              _buildStars(
                                  review['rating'] ?? 0),
                              if (isMyReview)
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 18,
                                  ),
                                  onPressed: () async {
                                    await ReviewsService
                                        .deleteReview(
                                        review['id']);
                                    _loadReviews();
                                  },
                                ),
                            ]),
                          ],
                        ),
                        if (review['comment'] != null &&
                            review['comment']
                                .isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(review['comment']),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}