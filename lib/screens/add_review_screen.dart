import 'package:flutter/material.dart';
import '../widgets/app_overflow_menu.dart';
import '../services/api_service.dart';
import '../services/session_manager.dart';

class AddReviewScreen extends StatefulWidget {
  final int stationId;
  final String stationName;

  const AddReviewScreen({
    super.key,
    this.stationId = 1,
    this.stationName = 'GreenVolt Charging Hub',
  });

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  int _rating = 5;
  bool _isSubmitting = false;
  final TextEditingController _titleController =
      TextEditingController(text: 'Fast and hassle-free charging');
  final TextEditingController _descController = TextEditingController(
      text: 'The charging process was smooth and the station was clean.');

  final Set<String> _selectedTags = {'Fast Charging', 'Clean Station'};
  final List<String> _availableTags = [
    'Fast Charging',
    'Easy Parking',
    'Clean Station',
    'Friendly Staff',
    'No Waiting',
    'Waiting Area',
  ];

  bool _recommend = true;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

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
          'Add Review',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Station Preview Card ───
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2EBE2)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 50,
                      height: 50,
                      color: const Color(0xFF006C49),
                      child: const Icon(Icons.ev_station, color: Colors.white, size: 28),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.stationName,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16201A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Ahmedabad • Booking #BK-10542',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: Color(0xFF6B7E72),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ─── Rating Section ───
            Center(
              child: Column(
                children: [
                  const Text(
                    'How was your experience?',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16201A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        icon: Icon(
                          star <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                          size: 34,
                          color: const Color(0xFFF59E0B),
                        ),
                        onPressed: () {
                          setState(() {
                            _rating = star;
                          });
                        },
                      );
                    }),
                  ),
                  Text(
                    _rating == 5
                        ? 'Excellent'
                        : _rating == 4
                            ? 'Good'
                            : _rating == 3
                                ? 'Average'
                                : 'Poor',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF006C49),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ─── Review Title ───
            const Text(
              'Review Title',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7E72),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD6E2D8)),
              ),
              child: TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF16201A),
                ),
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 14),

            // ─── Review Description ───
            const Text(
              'Review Description',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7E72),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD6E2D8)),
              ),
              child: TextField(
                controller: _descController,
                maxLines: 3,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: Color(0xFF16201A),
                ),
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.all(12),
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ─── Select Tags ───
            const Text(
              'Select Tags',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7E72),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableTags.map((tag) {
                final isSelected = _selectedTags.contains(tag);
                return InkWell(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedTags.remove(tag);
                      } else {
                        _selectedTags.add(tag);
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF006C49) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF006C49) : const Color(0xFFD6E2D8),
                      ),
                    ),
                    child: Text(
                      '• $tag',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : const Color(0xFF334638),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // ─── Add Photos ───
            const Text(
              'Add Photos',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7E72),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFD6E2D8), style: BorderStyle.solid),
                  ),
                  child: const Icon(Icons.add_a_photo_outlined, color: Color(0xFF006C49), size: 22),
                ),
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 64,
                    height: 64,
                    color: const Color(0xFF16201A),
                    child: const Icon(Icons.ev_station, color: Color(0xFF10B981)),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ─── Recommend Station ───
            const Text(
              'Would you recommend this station?',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF16201A),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Radio<bool>(
                  value: true,
                  groupValue: _recommend,
                  activeColor: const Color(0xFF006C49),
                  onChanged: (val) {
                    setState(() {
                      _recommend = val!;
                    });
                  },
                ),
                const Text('Yes', style: TextStyle(fontFamily: 'Inter', fontSize: 13)),
                const SizedBox(width: 20),
                Radio<bool>(
                  value: false,
                  groupValue: _recommend,
                  activeColor: const Color(0xFF006C49),
                  onChanged: (val) {
                    setState(() {
                      _recommend = val!;
                    });
                  },
                ),
                const Text('No', style: TextStyle(fontFamily: 'Inter', fontSize: 13)),
              ],
            ),

            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting
                    ? null
                    : () async {
                        final comment = _descController.text.trim().isNotEmpty
                            ? _descController.text.trim()
                            : _titleController.text.trim();
                        if (comment.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter your review comment.')),
                          );
                          return;
                        }
                        setState(() => _isSubmitting = true);
                        try {
                          await ApiService.createReview(
                            stationId: widget.stationId,
                            userId: SessionManager.userId,
                            rating: _rating,
                            comment: comment,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Thank you! Your review has been submitted.'),
                              backgroundColor: Color(0xFF006C49),
                            ),
                          );
                          Navigator.pop(context, true);
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: const Color(0xFFDC2626),
                            ),
                          );
                        } finally {
                          if (mounted) setState(() => _isSubmitting = false);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF006C49),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Submit Review',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
