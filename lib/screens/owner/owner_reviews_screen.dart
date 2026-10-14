import 'package:flutter/material.dart';
import 'reply_review_screen.dart';
import '../../widgets/app_overflow_menu.dart';

class OwnerReviewsScreen extends StatefulWidget {
  final bool showBackButton;

  const OwnerReviewsScreen({super.key, this.showBackButton = true});

  @override
  State<OwnerReviewsScreen> createState() => _OwnerReviewsScreenState();
}

class _OwnerReviewsScreenState extends State<OwnerReviewsScreen> {
  String _selectedStationFilter = 'All Stations';

  final List<Map<String, dynamic>> _reviews = [
    {
      'id': '1',
      'name': 'Marcus Thompson',
      'station': 'VoltHub Central',
      'rating': 5,
      'time': '2 hours ago',
      'content':
          'Excellent experience. Fast payment and easy connectivity once the charger was plugged. All the designated spots were clear.',
      'hasReply': false,
    },
    {
      'id': '2',
      'name': 'Sarah Jenkins',
      'station': 'VoltHub Central',
      'rating': 4,
      'time': 'Yesterday',
      'content':
          'Nice powerful fast charger. A bit busy around 5pm because cars are fully parked, but so glad we have DC fast chargers here.',
      'hasReply': true,
      'replyText':
          'Thanks for the feedback Sarah! We are installing 2 more speed sockets next month to reduce evening queues.',
      'showReply': true,
    },
    {
      'id': '3',
      'name': 'David Chen',
      'station': 'EcoCharge Suburbs',
      'rating': 5,
      'time': 'Oct 04, 2026',
      'content':
          'The best place to charge. Top speed and clean area, simple payment system. Super simple and fast.',
      'hasReply': false,
    },
  ];

  List<Map<String, dynamic>> get _filteredReviews {
    if (_selectedStationFilter == 'All Stations') return _reviews;
    return _reviews.where((r) => (r['station'] as String).contains(_selectedStationFilter)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: widget.showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF141E17)),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          'Reviews',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF141E17),
          ),
        ),
        actions: const [
          OwnerOverflowMenu(),
          SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Overall Rating Summary Card ───
            _buildRatingSummaryCard(),
            const SizedBox(height: 20),

            // ─── Filter By Station ───
            _buildStationFilterPills(),
            const SizedBox(height: 16),

            // ─── Reviews List ───
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredReviews.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildReviewItem(_filteredReviews[index]);
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2EBE2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left: Big 4.8 Rating
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  '4.8',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF141E17),
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (index) => const Icon(Icons.star_rounded, color: Color(0xFF10B981), size: 18),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '124 Customer Reviews',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 90, color: const Color(0xFFE2EBE2)),
          const SizedBox(width: 16),
          // Right: Star distribution bars
          Expanded(
            flex: 6,
            child: Column(
              children: [
                _buildRatingBar('5', 0.85, '85%'),
                _buildRatingBar('4', 0.10, '10%'),
                _buildRatingBar('3', 0.03, '3%'),
                _buildRatingBar('2', 0.01, '1%'),
                _buildRatingBar('1', 0.01, '1%'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(String stars, double progress, String percentText) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            stars,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 26,
            child: Text(
              percentText,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 10,
                color: Color(0xFF94A3B8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationFilterPills() {
    final filters = ['All Stations', 'VoltHub', 'EcoCharge'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Filter by Station',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: filters.map((f) {
            final isSelected = _selectedStationFilter == f;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(f),
                selected: isSelected,
                selectedColor: const Color(0xFF006C49),
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : const Color(0xFF475569),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected ? const Color(0xFF006C49) : const Color(0xFFCBD5E1),
                  ),
                ),
                onSelected: (val) {
                  if (val) setState(() => _selectedStationFilter = f);
                },
                showCheckmark: false,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    final hasReply = review['hasReply'] == true;
    final showReply = review['showReply'] == true;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                review['name'] as String,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF141E17),
                ),
              ),
              Text(
                review['time'] as String,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                index < (review['rating'] as int)
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: const Color(0xFF10B981),
                size: 16,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            review['content'] as String,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              color: Color(0xFF334155),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),

          // Owner reply preview box if answered
          if (hasReply && showReply) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: const Border(
                  left: BorderSide(color: Color(0xFF006C49), width: 3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Our Response:',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF006C49),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    review['replyText'] as String,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Reply Button
          Align(
            alignment: Alignment.centerRight,
            child: hasReply
                ? TextButton(
                    onPressed: () {
                      setState(() {
                        review['showReply'] = !(review['showReply'] as bool);
                      });
                    },
                    child: Text(
                      showReply ? 'Hide Reply' : 'View Reply',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF006C49),
                      ),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReplyReviewScreen(
                            authorName: review['name'] as String,
                            reviewText: review['content'] as String,
                            rating: (review['rating'] as int).toDouble(),
                            timeAgo: review['time'] as String,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.reply_rounded, size: 14, color: Color(0xFF006C49)),
                    label: const Text(
                      'Reply',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF006C49),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF006C49)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
