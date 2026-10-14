import 'package:flutter/material.dart';
import 'add_review_screen.dart';
import '../widgets/app_overflow_menu.dart';

class StationReviewsScreen extends StatefulWidget {
  final String stationName;
  final String rating;
  final String reviewsCount;

  const StationReviewsScreen({
    super.key,
    this.stationName = 'GreenVolt Charging Hub',
    this.rating = '4.8',
    this.reviewsCount = '324',
  });

  @override
  State<StationReviewsScreen> createState() => _StationReviewsScreenState();
}

class _StationReviewsScreenState extends State<StationReviewsScreen> {
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['All', '5★', '4★', '3★', 'Latest', 'Helpful'];

  final List<Map<String, dynamic>> _reviews = [
    {
      'author': 'Rahul Patel',
      'time': '2 days ago',
      'rating': 5,
      'title': 'Fast charging',
      'body':
          'Clean station, helpful staff. Charging started immediately. The 150kW speed was maintained throughout the session. Very impressed with the ease of payment via the app.',
      'helpful': 14,
    },
    {
      'author': 'Sarah Jenkins',
      'time': '1 week ago',
      'rating': 4,
      'title': 'Reliable Location',
      'body':
          'One of the few spots where all four chargers actually work! The lounge nearby has decent coffee while you wait. Docked one star because the parking area was slightly cluttered.',
      'helpful': 8,
    },
    {
      'author': 'David Chen',
      'time': '3 days ago',
      'rating': 5,
      'title': 'Top tier service',
      'body':
          'Best station in the city. The interface on the chargers themselves is very modern. App integration is seamless. No issues whatsoever.',
      'helpful': 22,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Color(0xFF16201A)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Review',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            color: Color(0xFF16201A),
          ),
        ),
        actions: const [
          DriverOverflowMenu(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddReviewScreen(stationName: widget.stationName),
            ),
          );
        },
        backgroundColor: const Color(0xFF006C49),
        child: const Icon(Icons.edit_outlined, color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header & Rating Distribution Card ───
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2EBE2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.stationName,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16201A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 18, color: Color(0xFFF59E0B)),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.rating} (${widget.reviewsCount} Reviews)',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7E72),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildRatingBar(5, 0.75, 220),
                  const SizedBox(height: 6),
                  _buildRatingBar(4, 0.20, 70),
                  const SizedBox(height: 6),
                  _buildRatingBar(3, 0.08, 20),
                  const SizedBox(height: 6),
                  _buildRatingBar(2, 0.03, 8),
                  const SizedBox(height: 6),
                  _buildRatingBar(1, 0.02, 6),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ─── Filter Pills ───
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final isSelected = _selectedFilterIndex == index;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedFilterIndex = index;
                      });
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF16201A) : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF16201A)
                              : const Color(0xFFD6E2D8),
                        ),
                      ),
                      child: Text(
                        _filters[index],
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? Colors.white : const Color(0xFF334638),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // ─── Reviews List ───
            Column(
              children: _reviews.map((rev) => _buildReviewCard(rev)).toList(),
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingBar(int stars, double progress, int count) {
    return Row(
      children: [
        Text(
          '$stars★',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7E72),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFEEF4EE),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF006C49)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 28,
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              color: Color(0xFF8A9A8E),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> rev) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFFE8F7EE),
                    child: Text(
                      (rev['author'] as String)[0],
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF006C49),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rev['author'],
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16201A),
                        ),
                      ),
                      Text(
                        rev['time'],
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: Color(0xFF8A9A8E),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: List.generate(
                  rev['rating'],
                  (_) => const Icon(Icons.star, size: 14, color: Color(0xFFF59E0B)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            rev['title'],
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF16201A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            rev['body'],
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              color: Color(0xFF5B7062),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.thumb_up_alt_outlined, size: 14, color: Color(0xFF8A9A8E)),
              const SizedBox(width: 4),
              Text(
                '${rev['helpful']} Helpful',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11.5,
                  color: Color(0xFF8A9A8E),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
