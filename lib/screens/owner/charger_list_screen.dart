import 'package:flutter/material.dart';
import 'add_charger_screen.dart';
import 'charging_details_screen.dart';
import '../../widgets/app_overflow_menu.dart';
import '../../services/api_service.dart';
import '../../services/session_manager.dart';

class ChargerListScreen extends StatefulWidget {
  final int? stationId;
  final String stationName;

  const ChargerListScreen({
    super.key,
    this.stationId,
    this.stationName = 'Downtown Hub - Block A',
  });

  @override
  State<ChargerListScreen> createState() => _ChargerListScreenState();
}

class _ChargerListScreenState extends State<ChargerListScreen> {
  String _selectedFilter = 'All';

  List<Map<String, dynamic>> _chargers = [];

  @override
  void initState() {
    super.initState();
    _loadChargers();
  }

  Future<void> _loadChargers() async {
    try {
      final rows = await ApiService.getChargers(
        stationId: widget.stationId,
        ownerId: widget.stationId == null ? SessionManager.userId : null,
      );
      final mapped = rows.map((c) {
        final rawStatus = (c['status'] ?? 'Available').toString();
        final isEnabled = c['is_enabled'] == 1 || c['is_enabled'] == true;
        Color statusColor = const Color(0xFF16A34A);
        Color statusBg = const Color(0xFFDCFCE7);
        IconData icon = Icons.power_rounded;
        String category = 'Available';
        String displayStatus = 'AVAILABLE';

        if (!isEnabled || rawStatus == 'Disabled' || rawStatus == 'Offline') {
          statusColor = const Color(0xFFDC2626);
          statusBg = const Color(0xFFFEE2E2);
          icon = Icons.power_off_rounded;
          category = 'Offline';
          displayStatus = rawStatus.toUpperCase();
        } else if (rawStatus == 'Charging' || rawStatus == 'Occupied') {
          statusColor = const Color(0xFF0284C7);
          statusBg = const Color(0xFFE0F2FE);
          icon = Icons.bolt_rounded;
          category = 'In Use';
          displayStatus = 'IN USE';
        }
        return {
          'dbId': c['id'],
          'id': '${c['name'] ?? 'Charger'}',
          'connector': '${c['connector_type'] ?? 'CCS2'} (${c['power_kw'] ?? 120}kW)',
          'status': displayStatus,
          'statusColor': statusColor,
          'statusBg': statusBg,
          'icon': icon,
          'iconColor': statusColor,
          'category': category,
        };
      }).toList();
      if (!mounted) return;
      setState(() => _chargers = mapped);
    } catch (_) {}
  }

  List<Map<String, dynamic>> get _filteredChargers {
    if (_selectedFilter.startsWith('All')) return _chargers;
    if (_selectedFilter.startsWith('Available')) {
      return _chargers.where((c) => c['category'] == 'Available').toList();
    }
    if (_selectedFilter.startsWith('In Use')) {
      return _chargers.where((c) => c['category'] == 'In Use').toList();
    }
    if (_selectedFilter.startsWith('Offline')) {
      return _chargers.where((c) => c['category'] == 'Offline').toList();
    }
    return _chargers;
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
          'Charger List',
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddChargerScreen(),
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
            // ─── Station Info Header ───
            _buildStationHeader(),
            const SizedBox(height: 16),

            // ─── Filter Pills ───
            _buildFilterPills(),
            const SizedBox(height: 16),

            // ─── Charger Bays List ───
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredChargers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                return _buildChargerTile(_filteredChargers[index]);
              },
            ),
            const SizedBox(height: 20),

            // ─── Station Overview Banner ───
            _buildOverviewBanner(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildStationHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.stationName,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF141E17),
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  '• 452 Industrial Way, San Francisco',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: Column(
              children: const [
                Text(
                  '99.8%',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF006C49),
                  ),
                ),
                Text(
                  'Uptime',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF059669),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPills() {
    final filters = ['All (12)', 'Available (8)', 'In Use (3)', 'Offline (1)'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                filter,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : const Color(0xFF475569),
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _selectedFilter = filter);
              },
              selectedColor: const Color(0xFF006C49),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? const Color(0xFF006C49) : const Color(0xFFCBD5E1),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChargerTile(Map<String, dynamic> item) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChargingDetailsScreen(
              chargerId: item['id'] as String,
              connectorType: item['connector'] as String,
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
          border: Border.all(color: const Color(0xFFE2EBE2)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (item['statusBg'] as Color),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item['icon'] as IconData, size: 22, color: item['iconColor'] as Color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['id'] as String,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF141E17),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item['connector'] as String,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: item['statusBg'] as Color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                item['status'] as String,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: item['statusColor'] as Color,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewBanner() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 110,
            width: double.infinity,
            child: Image.asset(
              'assets/images/metro_grid_station.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFF0F172A),
                child: const Center(
                  child: Icon(Icons.ev_station, color: Colors.white54, size: 40),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Station Overview',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF141E17),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'VoltHub gives real-time telemetry across all hardware and connectors.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
