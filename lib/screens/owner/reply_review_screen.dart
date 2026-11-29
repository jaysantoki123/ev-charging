import 'package:flutter/material.dart';
import '../../widgets/app_overflow_menu.dart';
import '../../services/api_service.dart';

class ReplyReviewScreen extends StatefulWidget {
  final int reviewId;
  final String authorName;
  final String reviewText;
  final double rating;
  final String timeAgo;

  const ReplyReviewScreen({
    super.key,
    this.reviewId = 1,
    this.authorName = 'Alex Johnson',
    this.reviewText =
        'The station was easy to find and the charging speed was great. However, one parking spot was blocked by an ICE car. Hope this can be improved!',
    this.rating = 5.0,
    this.timeAgo = '12 days ago • Verified Charger',
  });

  @override
  State<ReplyReviewScreen> createState() => _ReplyReviewScreenState();
}

class _ReplyReviewScreenState extends State<ReplyReviewScreen> {
  final TextEditingController _replyController = TextEditingController();

  final Map<String, String> _templates = {
    'Apologize & Resolve':
        'Hi ${ 'Alex' }, thank you for visiting us! We apologize for the blocked bay and are working with parking security to prevent ICEing.',
    'Addressing Issue':
        'Thanks for reporting this issue. We have alerted our site management team to enforce EV-only parking signs more clearly.',
    'High Speed Mention':
        'Glad you experienced our ultra-fast charging speeds! We look forward to powering your journey again soon.',
  };

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _applyTemplate(String key) {
    setState(() {
      _replyController.text = _templates[key] ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF141E17)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Reply to Review',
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
            // ─── Customer Review Card ───
            _buildOriginalReviewCard(),
            const SizedBox(height: 20),

            // ─── Reply Textarea Card ───
            _buildReplyInputCard(),
            const SizedBox(height: 16),

            // ─── Quick Templates ───
            _buildQuickTemplates(),
            const SizedBox(height: 20),

            // ─── Public Visibility Notice ───
            _buildPublicNotice(),
            const SizedBox(height: 24),

            // ─── Action Buttons ───
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (_replyController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please write a reply first')),
                    );
                    return;
                  }
                  try {
                    await ApiService.replyToReview(
                      widget.reviewId,
                      _replyController.text.trim(),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Public response published successfully!'),
                        backgroundColor: Color(0xFF006C49),
                      ),
                    );
                    Navigator.pop(context, true);
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString()), backgroundColor: const Color(0xFFDC2626)),
                    );
                  }
                },
                icon: const Icon(Icons.send_rounded, size: 16, color: Colors.white),
                label: const Text(
                  'Send Public Reply',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF006C49),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Discard Draft',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildOriginalReviewCard() {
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
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFEBF7F0),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    widget.authorName.isNotEmpty ? widget.authorName[0] : 'U',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF006C49),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.authorName,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF141E17),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.timeAgo,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < widget.rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: const Color(0xFF10B981),
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.reviewText,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: Color(0xFF334155),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyInputCard() {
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
              const Text(
                'Your Response',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF141E17),
                ),
              ),
              Text(
                '${_replyController.text.length}/500',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11.5,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _replyController,
            maxLines: 5,
            maxLength: 500,
            onChanged: (val) => setState(() {}),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'Write a thoughtful reply to ${widget.authorName.split(" ").first}...',
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickTemplates() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Templates',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF141E17),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _templates.keys.map((title) {
            return ActionChip(
              label: Text(title),
              onPressed: () => _applyTemplate(title),
              backgroundColor: const Color(0xFFF1F5F9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              labelStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPublicNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.public, size: 18, color: Color(0xFF16A34A)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Public Visibility: Your response will be visible to all users on the station profile. Please follow community guidelines.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                color: Color(0xFF166534),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
