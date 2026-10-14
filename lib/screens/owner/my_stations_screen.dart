import 'package:flutter/material.dart';
import 'station_details_screen.dart';
import 'add_station_screen.dart';
import '../../widgets/app_overflow_menu.dart';

class MyStationsScreen extends StatefulWidget {
  final bool showBackButton;

  const MyStationsScreen({super.key, this.showBackButton = false});

  @override
  State<MyStationsScreen> createState() => _MyStationsScreenState();
}

class _MyStationsScreenState extends State<MyStationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _activeFilter = 'All';

  final List<Map<String, dynamic>> _stations = [
    {
      'id': '1',
      'name': 'VoltHub Central',
      'status': 'Online',
      'isOnline': true,
      'address': 'Downtown District, Sector 4',
      'chargers': '11 Units (Level 2)',
      'sessionsToday': '42 Sessions',
      'revenue': '\$242.50',
    },
    {
      'id': '2',
      'name': 'EcoCharge Suburbs',
      'status': 'Online',
      'isOnline': true,
      'address': 'Greenwood Ave, Lot 12',
      'chargers': '4 Units (Level 2)',
      'sessionsToday': '18 Sessions',
      'revenue': '\$124.00',
    },
    {
      'id': '3',
      'name': 'Highway Express X',
      'status': 'Offline',
      'isOnline': false,
      'address': 'Interstate 95, Exit 42',
      'chargers': '12 Units (DC Fast)',
      'sessionsToday': '0 Sessions',
      'issue': 'Maintenance Fault: Issue Reported',
    },
    {
      'id': '4',
      'name': 'The Mall Plaza',
      'status': 'Online',
      'isOnline': true,
      'address': 'Southside Mall, Level P2',
      'chargers': '6 Units (Level 2)',
      'sessionsToday': '24 Sessions',
      'revenue': '\$186.20',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredStations {
    return _stations.where((s) {
      final matchesSearch = s['name']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          s['address'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      if (!matchesSearch) return false;

      if (_activeFilter == 'Online') return s['isOnline'] == true;
      if (_activeFilter == 'Offline') return s['isOnline'] == false;
      return true;
    }).toList();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter Stations',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: ['All', 'Online', 'Offline'].map((filter) {
                final isSelected = _activeFilter == filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  selectedColor: const Color(0xFF006C49),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF141E17),
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (val) {
                    setState(() => _activeFilter = filter);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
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
          'My Stations',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF141E17),
          ),
        ),
        actions: [
          const OwnerOverflowMenu(),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddStationScreen(),
            ),
          );
        },
        backgroundColor: const Color(0xFF006C49),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Search & Filters Bar ───
            _buildSearchAndFilterRow(),
            const SizedBox(height: 16),

            // ─── 4 Metrics Cards ───
            _buildMetricsOverview(),
            const SizedBox(height: 20),

            // ─── Stations List ───
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredStations.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildStationCard(_filteredStations[index]);
              },
            ),
            const SizedBox(height: 16),

            // ─── Register New Station Action Card ───
            _buildRegisterStationCard(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilterRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2EBE2)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() => _searchQuery = val);
              },
              decoration: InputDecoration(
                hintText: 'Search stations by name or address...',
                hintStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  color: Color(0xFF94A3B8),
                ),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B), size: 18),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: _showFilterSheet,
          icon: const Icon(Icons.tune_rounded, size: 16, color: Color(0xFF141E17)),
          label: const Text(
            'Filters',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF141E17),
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFE2EBE2)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricsOverview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  label: 'Total Stations',
                  value: '12',
                ),
              ),
              Container(width: 1, height: 40, color: const Color(0xFFE2EBE2)),
              Expanded(
                child: _buildMetricItem(
                  label: 'Total Chargers',
                  value: '48',
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFF1F5F1)),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  label: 'Today Revenue',
                  value: '\$1,240',
                  valueColor: const Color(0xFF006C49),
                ),
              ),
              Container(width: 1, height: 40, color: const Color(0xFFE2EBE2)),
              Expanded(
                child: _buildMetricItem(
                  label: 'Avg Utilization',
                  value: '84%',
                  valueColor: const Color(0xFF10B981),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: valueColor ?? const Color(0xFF141E17),
          ),
        ),
      ],
    );
  }

  Widget _buildStationCard(Map<String, dynamic> station) {
    final isOnline = station['isOnline'] == true;
    final hasIssue = station['issue'] != null;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StationDetailsScreen(
              stationName: station['name'] as String,
              status: station['status'] as String,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasIssue ? const Color(0xFFFECACA) : const Color(0xFFE2EBE2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Station Name, Online/Offline Pill, Arrow
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          station['name'] as String,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF141E17),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isOnline
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: isOnline
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFDC2626),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              station['status'] as String,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isOnline
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFDC2626),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFF475569)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              station['address'] as String,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),

            // Metrics row: Chargers, Bookings Today
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Chargers',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10.5,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        station['chargers'] as String,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF141E17),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bookings Today',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10.5,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        station['sessionsToday'] as String,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF141E17),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (station['revenue'] != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'Revenue (24h): ',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    station['revenue'] as String,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF006C49),
                    ),
                  ),
                ],
              ),
            ],

            if (hasIssue) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.build_circle_outlined, size: 16, color: Color(0xFFDC2626)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        station['issue'] as String,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterStationCard() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AddStationScreen(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFBBF7D0), width: 1.5),
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEBF7F0),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Color(0xFF006C49), size: 24),
            ),
            const SizedBox(height: 10),
            const Text(
              'Register New Station',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF141E17),
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Expand your charging network today',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
