import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'book_slot_screen.dart';
import 'station_reviews_screen.dart';
import 'charger_detail_screen.dart';
import 'navigation_screen.dart';
import '../widgets/app_overflow_menu.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';

class StationDetailScreen extends StatefulWidget {
  final int stationId;
  final String stationName;
  final String rating;
  final String reviewsCount;

  const StationDetailScreen({
    super.key,
    this.stationId = 1,
    this.stationName = 'Charging Station',
    this.rating = '4.8',
    this.reviewsCount = '0',
  });

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _station = {};
  List<Map<String, dynamic>> _chargers = [];
  List<Map<String, dynamic>> _reviews = [];
  LatLng? _userLocation;

  String get _stationName =>
      (_station['name'] ?? widget.stationName).toString();
  String get _address => (_station['address'] ?? '').toString();
  double get _lat =>
      double.tryParse('${_station['latitude'] ?? 0}') ?? 0;
  double get _lng =>
      double.tryParse('${_station['longitude'] ?? 0}') ?? 0;
  String get _rating =>
      (_station['rating'] ?? widget.rating).toString();
  String get _reviewsCount =>
      (_station['reviews_count'] ?? widget.reviewsCount).toString();
  String get _phone =>
      (_station['phone'] ?? '+91 00000 00000').toString();
  double get _pricePerKwh =>
      double.tryParse('${_station['price_per_kwh'] ?? 18}') ?? 18;
  bool get _isOnline =>
      _station['is_online'] == 1 || _station['is_online'] == true;

  int get _totalChargers => _chargers.length;
  int get _availableChargers =>
      _chargers.where((c) => c['status'] == 'available').length;
  int get _busyChargers =>
      _chargers.where((c) => c['status'] == 'in_use' || c['status'] == 'busy').length;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    // Fetch user GPS, station detail, chargers, reviews in parallel
    final futures = await Future.wait([
      LocationService.getCurrentLocation(),
      ApiService.getStationDetail(widget.stationId),
      ApiService.getChargers(stationId: widget.stationId),
      ApiService.getReviews(stationId: widget.stationId),
    ]);
    if (!mounted) return;
    setState(() {
      _userLocation = futures[0] as LatLng?;
      _station = (futures[1] as Map<String, dynamic>?) ?? {};
      _chargers = List<Map<String, dynamic>>.from(futures[2] as List? ?? []);
      _reviews = List<Map<String, dynamic>>.from(futures[3] as List? ?? []);
      _isLoading = false;
    });
  }

  String get _distanceLabel {
    if (_userLocation != null && _lat != 0 && _lng != 0) {
      return LocationService.formatDistance(
        _userLocation!,
        LatLng(_lat, _lng),
      );
    }
    return '';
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
                  content: Text('Sharing $_stationName details...'),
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006C49)))
          : SingleChildScrollView(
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
                                Colors.black.withValues(alpha: 0.85),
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
                              _stationName,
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
                                  '$_rating ($_reviewsCount reviews)',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                if (_distanceLabel.isNotEmpty) ...[
                                  const SizedBox(width: 10),
                                  Icon(Icons.near_me_rounded,
                                      size: 14, color: Colors.white.withValues(alpha: 0.8)),
                                  const SizedBox(width: 3),
                                  Text(
                                    _distanceLabel,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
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
                        // ─── Navigate to Station Button ───
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: (_lat == 0 && _lng == 0)
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => NavigationScreen(
                                          stationName: _stationName,
                                          stationAddress: _address,
                                          destination: LatLng(_lat, _lng),
                                        ),
                                      ),
                                    );
                                  },
                            icon: const Icon(Icons.navigation_rounded,
                                size: 20, color: Colors.white),
                            label: const Text(
                              'Navigate to Station',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF16201A),
                              disabledBackgroundColor: const Color(0xFF16201A).withValues(alpha: 0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ─── 3 Stats Row (Total, Available, Busy) ───
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatBox(
                                title: 'TOTAL',
                                count: '$_totalChargers',
                                label: 'Chargers',
                                bgColor: Colors.white,
                                textColor: const Color(0xFF16201A),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildStatBox(
                                title: 'AVAILABLE',
                                count: '$_availableChargers',
                                label: 'Ready',
                                bgColor: const Color(0xFFE8F7EE),
                                textColor: const Color(0xFF0D824B),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildStatBox(
                                title: 'BUSY',
                                count: '$_busyChargers',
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
                                text: _address,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Divider(color: Color(0xFFF0F4F0), height: 1),
                              ),
                              _buildInfoRow(
                                icon: Icons.phone_outlined,
                                text: _phone,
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
                                      color: _isOnline
                                          ? const Color(0xFFE8F7EE)
                                          : const Color(0xFFFEE2E2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _isOnline ? 'OPEN NOW' : 'OFFLINE',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: _isOnline
                                            ? const Color(0xFF0D824B)
                                            : const Color(0xFFDC2626),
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
                                children: [
                                  const Text(
                                    'PRICING',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF10B981),
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '₹${_pricePerKwh.toStringAsFixed(0)} /kWh',
                                    style: const TextStyle(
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
                                        '$_rating ($_reviewsCount reviews)',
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
                                            stationId: widget.stationId,
                                            stationName: _stationName,
                                            rating: _rating,
                                            reviewsCount: _reviewsCount,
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
                              if (_reviews.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF7FAF7),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'No reviews yet. Be the first to review!',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12.5,
                                      color: Color(0xFF5B7062),
                                    ),
                                  ),
                                )
                              else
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
                                        children: [
                                          Text(
                                            (_reviews[0]['user_name'] ?? 'User').toString(),
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF16201A),
                                            ),
                                          ),
                                          Row(
                                            children: List.generate(
                                              5,
                                              (i) => Icon(
                                                Icons.star,
                                                size: 14,
                                                color: i < (int.tryParse('${_reviews[0]['rating'] ?? 5}') ?? 5)
                                                    ? const Color(0xFFF59E0B)
                                                    : const Color(0xFFD1D5DB),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '"${_reviews[0]['comment'] ?? ''}"',
                                        style: const TextStyle(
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
                        Text(
                          'Available Connectors ($_totalChargers)',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16201A),
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (_chargers.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            alignment: Alignment.center,
                            child: const Text(
                              'No chargers listed for this station.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                color: Color(0xFF8A9A8E),
                              ),
                            ),
                          )
                        else
                          ...List.generate(_chargers.length, (i) {
                            final c = _chargers[i];
                            final cName = (c['name'] ?? 'Charger ${i + 1}').toString();
                            final cType = (c['connector_type'] ?? 'CCS2').toString();
                            final cPower = (c['power_kw'] ?? 0).toString();
                            final cStatus = (c['status'] ?? 'available').toString();
                            final isAvail = cStatus == 'available';
                            final statusLabel = isAvail
                                ? 'AVAILABLE'
                                : cStatus.toUpperCase().replaceAll('_', ' ');
                            return Padding(
                              padding: EdgeInsets.only(bottom: i < _chargers.length - 1 ? 10 : 0),
                              child: _buildConnectorCard(
                                context: context,
                                chargerId: int.tryParse('${c['id'] ?? 0}') ?? 0,
                                title: cName,
                                specs: '$cType • $cPower kW',
                                status: statusLabel,
                                isAvailable: isAvail,
                              ),
                            );
                          }),

                        const SizedBox(height: 100), // Spacing for floating bottom button
                      ],
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _isLoading
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final firstAvail = _chargers.firstWhere(
                      (c) => c['status'] == 'available',
                      orElse: () => _chargers.isNotEmpty ? _chargers[0] : {},
                    );
                    final chargerName = (firstAvail['name'] ?? 'Charger #01').toString();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookSlotScreen(
                          stationName: _stationName,
                          chargerTitle: chargerName,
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
              color: textColor.withValues(alpha: 0.8),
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
              color: textColor.withValues(alpha: 0.8),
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
    required int chargerId,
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
