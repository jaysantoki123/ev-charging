import 'package:flutter/material.dart';
import 'owner_notifications_screen.dart';
import 'add_charger_screen.dart';
import 'owner_reviews_screen.dart';
import 'add_station_screen.dart';
import '../../widgets/app_overflow_menu.dart';
import '../../services/api_service.dart';
import '../../services/session_manager.dart';

class OwnerDashboardScreen extends StatefulWidget {
  final Function(int)? onTabChange;

  const OwnerDashboardScreen({super.key, this.onTabChange});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  String _ownerName = SessionManager.userName;
  double _totalRevenue = 0;
  int _activeSessions = 0;
  int _availableBays = 0;
  int _totalBays = 0;
  int _totalBookings = 0;
  List<Map<String, dynamic>> _recentBookings = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      final data = await ApiService.getOwnerDashboard(SessionManager.userId);
      final owner = data['owner'] as Map<String, dynamic>?;
      final metrics = data['metrics'] as Map<String, dynamic>?;
      final recent = data['recent_bookings'] as List?;
      if (!mounted) return;
      setState(() {
        if (owner != null) {
          _ownerName = (owner['name'] ?? SessionManager.userName).toString();
        }
        if (metrics != null) {
          _totalRevenue = double.tryParse('${metrics['total_revenue'] ?? 0}') ?? 0;
          _activeSessions = int.tryParse('${metrics['active_sessions'] ?? 0}') ?? 0;
          _availableBays = int.tryParse('${metrics['available_bays'] ?? 0}') ?? 0;
          _totalBays = int.tryParse('${metrics['total_bays'] ?? 0}') ?? 0;
          _totalBookings = int.tryParse('${metrics['total_bookings'] ?? 0}') ?? 0;
        }
        if (recent != null) {
          _recentBookings = recent.map((e) => Map<String, dynamic>.from(e)).toList();
        }
      });
    } catch (_) {}
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 16,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF141E17),
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF141E17)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OwnerNotificationsScreen(),
                    ),
                  );
                },
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const OwnerOverflowMenu(),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Greeting & Quick Actions Header ───
            _buildGreetingHeader(),
            const SizedBox(height: 20),

            // ─── Key Metrics (Revenue, Active Sessions, Availability, Bookings) ───
            _buildMetricsGrid(),
            const SizedBox(height: 24),

            // ─── Recent Activity Section ───
            _buildRecentActivityHeader(),
            const SizedBox(height: 12),
            _buildRecentActivityList(),
            const SizedBox(height: 24),

            // ─── Charger Bay Real-time Monitoring ───
            _buildBayMonitoringHeader(),
            const SizedBox(height: 12),
            _buildBayMonitoringGrid(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2EBE2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, $_ownerName',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF141E17),
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Here is what's happening across your stations today.",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: Color(0xFF64748B),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddStationScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18, color: Color(0xFF006C49)),
                  label: const Text(
                    'Station',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF006C49),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF006C49), width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    backgroundColor: const Color(0xFFEBF7F0),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddChargerScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.bolt, size: 18, color: Colors.white),
                  label: const Text(
                    'Charger',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005438),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                label: 'REVENUE TODAY',
                value: '₹${_totalRevenue.toStringAsFixed(2)}',
                badgeText: '+12%',
                badgePositive: true,
                icon: Icons.trending_up_rounded,
                iconColor: const Color(0xFF10B981),
                iconBg: const Color(0xFFECFDF5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                label: 'ACTIVE SESSIONS',
                value: '$_activeSessions',
                valueSuffix: 'Charging Now',
                icon: Icons.bolt_rounded,
                iconColor: const Color(0xFF0284C7),
                iconBg: const Color(0xFFE0F2FE),
                showBoltSuffix: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                label: 'AVAILABILITY',
                value: '$_availableBays/$_totalBays',
                valueSuffix: 'Available',
                icon: Icons.speed_rounded,
                iconColor: const Color(0xFF059669),
                iconBg: const Color(0xFFD1FAE5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                label: 'BOOKINGS',
                value: '$_totalBookings',
                valueSuffix: 'Total',
                icon: Icons.calendar_today_rounded,
                iconColor: const Color(0xFF6366F1),
                iconBg: const Color(0xFFEEF2FF),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String label,
    required String value,
    String? valueSuffix,
    String? badgeText,
    bool badgePositive = true,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    bool showBoltSuffix = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.6,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF141E17),
                ),
              ),
              if (badgeText != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_upward, size: 10, color: Color(0xFF16A34A)),
                      Text(
                        badgeText,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (valueSuffix != null) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                if (showBoltSuffix)
                  const Padding(
                    padding: EdgeInsets.only(right: 3),
                    child: Icon(Icons.bolt, size: 13, color: Color(0xFF0284C7)),
                  ),
                Text(
                  valueSuffix,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: showBoltSuffix ? const Color(0xFF0284C7) : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentActivityHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF141E17),
          ),
        ),
        GestureDetector(
          onTap: () {
            widget.onTabChange?.call(3); // Go to bookings
          },
          child: const Text(
            'View All',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF006C49),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivityList() {
    if (_recentBookings.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2EBE2)),
        ),
        child: const Center(
          child: Text(
            'No recent bookings yet.',
            style: TextStyle(fontFamily: 'Inter', color: Color(0xFF64748B)),
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Column(
        children: List.generate(_recentBookings.length, (i) {
          final b = _recentBookings[i];
          final status = (b['status'] ?? 'Upcoming').toString();
          final isCompleted = status == 'Completed';
          return Column(
            children: [
              if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F1)),
              _buildActivityTile(
                icon: isCompleted ? Icons.check_circle_rounded : Icons.bolt_rounded,
                iconColor: isCompleted ? const Color(0xFF10B981) : const Color(0xFF0284C7),
                iconBg: isCompleted ? const Color(0xFFECFDF5) : const Color(0xFFE0F2FE),
                title: '${b['driver_name'] ?? 'Driver'} • $status',
                subtitle: '${b['station_name'] ?? ''} • ₹${b['estimated_cost'] ?? '0'}',
                time: '${b['time_slot'] ?? ''}',
                isFirst: i == 0,
                onTap: () => widget.onTabChange?.call(3),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildActivityTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required String time,
    bool isFirst = false,
    bool isLast = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF141E17),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    ),
  );
  }

  Widget _buildBayMonitoringHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Charger Bay Real-time Monitoring',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF141E17),
          ),
        ),
        GestureDetector(
          onTap: () {
            widget.onTabChange?.call(2); // Go to Live Charge tab
          },
          child: const Text(
            'Live View',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF006C49),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBayMonitoringGrid() {
    final bays = [
      {'name': 'Bay 01', 'status': 'Available', 'color': const Color(0xFF10B981)},
      {'name': 'Bay 02', 'status': 'Available', 'color': const Color(0xFF10B981)},
      {'name': 'Bay 03', 'status': 'Occupied', 'color': const Color(0xFF0284C7)},
      {'name': 'Bay 04', 'status': 'Occupied', 'color': const Color(0xFF0284C7)},
      {'name': 'Bay 05', 'status': 'Available', 'color': const Color(0xFF10B981)},
      {'name': 'Bay 06', 'status': 'Available', 'color': const Color(0xFF10B981)},
    ];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.2,
      ),
      itemCount: bays.length,
      itemBuilder: (context, index) {
        final item = bays[index];
        final isAvailable = item['status'] == 'Available';
        final statusColor = item['color'] as Color;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isAvailable
                  ? const Color(0xFFD1FAE5)
                  : const Color(0xFFBAE6FD),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isAvailable
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isAvailable ? Icons.power_rounded : Icons.bolt_rounded,
                  color: statusColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item['name'] as String,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF141E17),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item['status'] as String,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
