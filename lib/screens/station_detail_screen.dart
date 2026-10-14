import 'package:flutter/material.dart';
import 'book_slot_screen.dart';
import 'station_reviews_screen.dart';
import 'charger_detail_screen.dart';
import '../widgets/app_overflow_menu.dart';

class StationDetailScreen extends StatelessWidget {
  final String stationName;
  final String rating;
  final String reviewsCount;

  const StationDetailScreen({
    super.key,
    this.stationName = 'GreenGrid Central',
    this.rating = '4.8',
    this.reviewsCount = '324',
  });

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
          'Station Detail',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            color: Color(0xFF16201A),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Color(0xFF16201A), size: 20),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Sharing $stationName details...'),
                  backgroundColor: const Color(0xFF006C49),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
          ),
          const DriverOverflowMenu(),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Hero Image with Gradient Overlay ───
            Stack(
              children: [
                SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: Image.asset(
                    'assets/images/ev_station_banner.png',
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.85),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stationName,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '$rating ($reviewsCount reviews)',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── 3 Stats Row (Total, Available, Busy) ───
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatBox(
                          title: 'TOTAL',
                          count: '8',
                          label: 'Chargers',
                          bgColor: Colors.white,
                          textColor: const Color(0xFF16201A),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatBox(
                          title: 'AVAILABLE',
                          count: '5',
                          label: 'Ready',
                          bgColor: const Color(0xFFE8F7EE),
                          textColor: const Color(0xFF0D824B),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatBox(
                          title: 'BUSY',
                          count: '2',
                          label: 'In Use',
                          bgColor: const Color(0xFFFFF4E5),
                          textColor: const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ─── Station Info Card ───
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2EBE2)),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          icon: Icons.location_on_outlined,
                          text: '$stationName, 456 Innovation Way, San Francisco, CA',
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(color: Color(0xFFF0F4F0), height: 1),
                        ),
                        _buildInfoRow(
                          icon: Icons.phone_outlined,
                          text: '+1 (548) 012-3456',
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(color: Color(0xFFF0F4F0), height: 1),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.access_time_rounded,
                                size: 18, color: Color(0xFF6B7E72)),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                '24/7 Operations',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF16201A),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F7EE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'OPEN NOW',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0D824B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ─── Pricing Card ───
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16201A),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'PRICING',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF10B981),
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '\$0.42 /kWh',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF006C49),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.bolt, color: Colors.white, size: 22),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ─── Reviews Snippet Card ───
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Reviews',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF16201A),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF59E0B)),
                                const SizedBox(width: 3),
                                Text(
                                  '$rating ($reviewsCount reviews)',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12.5,
                                    color: Color(0xFF6B7E72),
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => StationReviewsScreen(
                                      stationName: stationName,
                                      rating: rating,
                                      reviewsCount: reviewsCount,
                                    ),
                                  ),
                                );
                              },
                              child: const Text(
                                'SEE ALL REVIEWS >',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF006C49),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7FAF7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: const [
                                  Text(
                                    'Rahul Patel',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF16201A),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Icon(Icons.star, size: 14, color: Color(0xFFF59E0B)),
                                      Icon(Icons.star, size: 14, color: Color(0xFFF59E0B)),
                                      Icon(Icons.star, size: 14, color: Color(0xFFF59E0B)),
                                      Icon(Icons.star, size: 14, color: Color(0xFFF59E0B)),
                                      Icon(Icons.star, size: 14, color: Color(0xFFF59E0B)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                '"Very fast charging and very clean station!"',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12.5,
                                  color: Color(0xFF5B7062),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ─── Available Connectors ───
                  const Text(
                    'Available Connectors',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16201A),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildConnectorCard(
                    context: context,
                    title: 'Charger 01',
                    specs: 'DC Fast • 150 kW • CCS2',
                    status: 'AVAILABLE',
                    isAvailable: true,
                  ),
                  const SizedBox(height: 10),
                  _buildConnectorCard(
                    context: context,
                    title: 'Charger 02',
                    specs: 'DC Fast • 150 kW • CCS2',
                    status: 'IN USE',
                    isAvailable: false,
                  ),
                  const SizedBox(height: 10),
                  _buildConnectorCard(
                    context: context,
                    title: 'Charger 03',
                    specs: 'Level 2 • 22 kW • Type 2',
                    status: 'AVAILABLE',
                    isAvailable: true,
                  ),

                  const SizedBox(height: 100), // Spacing for floating bottom button
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookSlotScreen(
                    stationName: stationName,
                    chargerTitle: 'DC Fast Charger #03',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.bolt, color: Colors.white, size: 20),
            label: const Text(
              'Book a Slot',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16201A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 4,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox({
    required String title,
    required String count,
    required String label,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textColor.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF6B7E72)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF16201A),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectorCard({
    required BuildContext context,
    required String title,
    required String specs,
    required String status,
    required bool isAvailable,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChargerDetailScreen(chargerTitle: title),
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2EBE2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F7F3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.power_rounded,
                  color: Color(0xFF006C49),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16201A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    specs,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFF6B7E72),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isAvailable
                  ? const Color(0xFFE8F7EE)
                  : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isAvailable
                    ? const Color(0xFF0D824B)
                    : const Color(0xFFDC2626),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
}
