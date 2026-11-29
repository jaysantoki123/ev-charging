import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'booking_summary_screen.dart';
import 'navigation_screen.dart';
import '../widgets/app_overflow_menu.dart';
import '../services/api_service.dart';
import '../services/session_manager.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['All', 'Upcoming', 'Active', 'Completed'];
  bool _isLoading = true;
  List<Map<String, dynamic>> _bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    try {
      final rows = await ApiService.getBookings(userId: SessionManager.userId);
      if (!mounted) return;
      setState(() {
        _bookings = rows;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(int bookingId, String newStatus) async {
    try {
      await ApiService.updateBookingStatus(bookingId, newStatus);
      await _loadBookings();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking updated to $newStatus'),
          backgroundColor: const Color(0xFF006C49),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: const Color(0xFFDC2626)),
      );
    }
  }

  int get _upcomingCount => _bookings.where((b) => b['status'] == 'Upcoming').length;
  int get _activeCount => _bookings
      .where((b) => b['status'] == 'Active' || b['status'] == 'Charging Now')
      .length;
  int get _completedCount => _bookings.where((b) => b['status'] == 'Completed').length;

  List<Map<String, dynamic>> get _filteredBookings {
    final filter = _filters[_selectedFilterIndex];
    if (filter == 'All') return _bookings;
    if (filter == 'Active') {
      return _bookings
          .where((b) => b['status'] == 'Active' || b['status'] == 'Charging Now')
          .toList();
    }
    return _bookings.where((b) => b['status'] == filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'My Bookings',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            color: Color(0xFF16201A),
          ),
        ),
        actions: const [
          DriverOverflowMenu(),
          SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadBookings,
        color: const Color(0xFF006C49),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Top 3 Stat Counter Cards ───
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Upcoming',
                      count: '$_upcomingCount',
                      isHighlighted: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Active',
                      count: '$_activeCount',
                      isHighlighted: false,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Completed',
                      count: '$_completedCount',
                      isHighlighted: false,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ─── Filter Pills ───
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_filters.length, (index) {
                    final isSelected = _selectedFilterIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => setState(() => _selectedFilterIndex = index),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF16201A) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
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
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? Colors.white : const Color(0xFF334638),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 20),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF006C49)),
                  ),
                )
              else if (_filteredBookings.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2EBE2)),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.ev_station_outlined, size: 36, color: Color(0xFF8A9A8E)),
                      SizedBox(height: 10),
                      Text(
                        'No bookings in this category yet.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5A5A6E),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ..._filteredBookings.map((b) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _buildBookingCard(b),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String count,
    required bool isHighlighted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFF16201A) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isHighlighted ? const Color(0xFF16201A) : const Color(0xFFE2EBE2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: isHighlighted ? Colors.white : const Color(0xFF16201A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isHighlighted ? const Color(0xFFB7C9BE) : const Color(0xFF6B7E72),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> b) {
    final id = int.tryParse('${b['id'] ?? 0}') ?? 0;
    final status = (b['status'] ?? 'Upcoming').toString();
    final isActive = status == 'Charging Now' || status == 'Active';
    final isUpcoming = status == 'Upcoming';
    final dateStr = (b['booking_date'] ?? '').toString().split('T').first;

    Color badgeBg = const Color(0xFFDCFCE7);
    Color badgeColor = const Color(0xFF16A34A);
    if (isActive) {
      badgeBg = const Color(0xFFE0F2FE);
      badgeColor = const Color(0xFF0284C7);
    } else if (isUpcoming) {
      badgeBg = const Color(0xFFFEF3C7);
      badgeColor = const Color(0xFFD97706);
    } else if (status == 'Cancelled') {
      badgeBg = const Color(0xFFFEE2E2);
      badgeColor = const Color(0xFFDC2626);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive ? const Color(0xFF006C49) : const Color(0xFFE2EBE2),
          width: isActive ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${b['booking_code'] ?? 'VN-BOOKING'}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7E72),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            (b['station_name'] ?? 'Charging Station').toString(),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF16201A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${b['charger_name'] ?? 'Fast Charger'} • ${b['vehicle_info'] ?? 'EV'}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              color: Color(0xFF6B7E72),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF006C49)),
                  const SizedBox(width: 6),
                  Text(
                    '$dateStr • ${b['time_slot'] ?? ''}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF16201A),
                    ),
                  ),
                ],
              ),
              Text(
                '₹${b['estimated_cost'] ?? '0'}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF006C49),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (isUpcoming) ...[
                OutlinedButton.icon(
                  onPressed: () {
                    final lat = double.tryParse('${b['latitude'] ?? 23.0225}') ?? 23.0225;
                    final lng = double.tryParse('${b['longitude'] ?? 72.5714}') ?? 72.5714;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NavigationScreen(
                          stationName: (b['station_name'] ?? 'Charging Station').toString(),
                          stationAddress: (b['station_address'] ?? 'Gujarat, India').toString(),
                          destination: LatLng(lat, lng),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.navigation_outlined, size: 16),
                  label: const Text('Navigate'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF006C49),
                    side: const BorderSide(color: Color(0xFF006C49)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _updateStatus(id, 'Cancelled'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _updateStatus(id, 'Charging Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF006C49),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Start', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ] else if (isActive) ...[
                OutlinedButton.icon(
                  onPressed: () {
                    final lat = double.tryParse('${b['latitude'] ?? 23.0225}') ?? 23.0225;
                    final lng = double.tryParse('${b['longitude'] ?? 72.5714}') ?? 72.5714;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NavigationScreen(
                          stationName: (b['station_name'] ?? 'Charging Station').toString(),
                          stationAddress: (b['station_address'] ?? 'Gujarat, India').toString(),
                          destination: LatLng(lat, lng),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.navigation_outlined, size: 16),
                  label: const Text('Navigate'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF006C49),
                    side: const BorderSide(color: Color(0xFF006C49)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _updateStatus(id, 'Completed'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16201A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Complete Session', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ] else
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const BookingSummaryScreen()),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF16201A),
                      side: const BorderSide(color: Color(0xFFD6E2D8)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('View Summary', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
