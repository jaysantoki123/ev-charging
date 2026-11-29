import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/station_banner.dart';
import 'station_detail_screen.dart';
import 'book_slot_screen.dart';
import '../widgets/app_overflow_menu.dart';
import '../services/api_service.dart';
import '../services/session_manager.dart';
import '../services/location_service.dart';
import 'navigation_screen.dart';

class MapScreen extends StatefulWidget {
  final Function(int)? onTabChange;
  final bool initialShowMap;

  const MapScreen({
    super.key,
    this.onTabChange,
    this.initialShowMap = false,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  bool _isMapView = false;
  bool _isMapReady = false;
  int _selectedStationIndex = 0;
  int _selectedFilterIndex = 0;
  final Set<int> _favoriteIndices = {0};

  static const List<String> _filters = [
    'All',
    'Nearby',
    'Available',
    'Fast Charging',
  ];

  List<Map<String, dynamic>> _stationsData = [];
  bool _isLoadingStations = true;
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    _isMapView = widget.initialShowMap;
    _selectedStationIndex = 0;
    _initLocationAndStations();
  }

  Future<void> _initLocationAndStations() async {
    final pos = await LocationService.getCurrentLocation();
    if (mounted && pos != null) {
      setState(() => _currentLocation = pos);
      _safeMapMove(pos, 13.5);
    }
    await _loadStations();
  }

  Future<void> _loadStations() async {
    try {
      final rows = await ApiService.getStations(userId: SessionManager.userId);
      final mapped = <Map<String, dynamic>>[];
      final favSet = <int>{};
      for (int i = 0; i < rows.length; i++) {
        final s = rows[i];
        final lat = double.tryParse('${s['latitude'] ?? 37.7749}') ?? 37.7749;
        final lng = double.tryParse('${s['longitude'] ?? -122.4194}') ?? -122.4194;
        final avail = int.tryParse('${s['available_chargers'] ?? 0}') ?? 0;
        final total = int.tryParse('${s['total_chargers'] ?? 1}') ?? 1;
        final price = double.tryParse('${s['price_per_kwh'] ?? 18}') ?? 18;
        final isOnline = s['is_online'] == 1 || s['is_online'] == true;
        final isFav = s['is_favorite'] == 1 || s['is_favorite'] == true;
        if (isFav) favSet.add(i);

        mapped.add({
          'id': int.tryParse('${s['id'] ?? 1}') ?? 1,
          'name': (s['name'] ?? '').toString(),
          'address': (s['address'] ?? '').toString(),
          'distance': _currentLocation != null
              ? LocationService.formatDistance(_currentLocation!, LatLng(lat, lng))
              : (s['distance_label'] ?? '2.0 km away').toString(),
          'rating': (s['rating'] ?? '4.8').toString(),
          'reviewsCount': (s['reviews_count'] ?? '0').toString(),
          'status': (s['status'] ?? 'Open').toString(),
          'price': '₹${price.toStringAsFixed(0)}/kWh',
          'pricePerKwh': price,
          'chargers': '$avail/$total',
          'typeBadge': (s['type_badge'] ?? 'DC Fast • CCS2').toString(),
          'image': (s['image_url'] ?? 'assets/images/ev_station_banner.png').toString(),
          'point': LatLng(lat, lng),
          'isAvailable': isOnline && avail > 0,
          'category': (s['category'] ?? 'Fast Charging').toString(),
        });
      }
      if (!mounted) return;
      setState(() {
        _stationsData = mapped;
        _favoriteIndices
          ..clear()
          ..addAll(favSet);
        _isLoadingStations = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingStations = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _safeMapMove(LatLng point, double zoom) {
    try {
      if (_isMapReady) {
        _mapController.move(point, zoom);
      }
    } catch (_) {}
  }

  int get _safeIndex {
    try {
      if (_selectedStationIndex >= 0 && _selectedStationIndex < _stationsData.length) {
        return _selectedStationIndex;
      }
    } catch (_) {}
    return 0;
  }

  List<Map<String, dynamic>> get _filteredStations {
    final query = (_searchController.text).trim().toLowerCase();

    return _stationsData.where((station) {
      final name = (station['name'] ?? '').toString().toLowerCase();
      final address = (station['address'] ?? '').toString().toLowerCase();

      final matchesQuery = query.isEmpty || name.contains(query) || address.contains(query);
      if (!matchesQuery) return false;

      final filterIndex = _selectedFilterIndex;
      if (filterIndex == 1) {
        // Nearby
        return true;
      } else if (filterIndex == 2) {
        // Available
        return station['isAvailable'] == true;
      } else if (filterIndex == 3) {
        // Fast Charging
        final badge = (station['typeBadge'] ?? '').toString().toLowerCase();
        return badge.contains('fast');
      }

      return true; // All
    }).toList();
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
          onPressed: () {
            if (widget.onTabChange != null) {
              widget.onTabChange!(0); // return to Dashboard
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        centerTitle: true,
        title: Text(
          _isMapView ? 'Maps' : 'Stations',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            color: Color(0xFF16201A),
          ),
        ),
        actions: [
          const DriverOverflowMenu(),
          const SizedBox(width: 4),
        ],
      ),
      body: _isMapView ? _buildMapView() : _buildListView(),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // ─── LIST VIEW (Screenshot 3: Stations Page Feed) ────────────
  // ─────────────────────────────────────────────────────────────
  Widget _buildListView() {
    final displayedStations = _filteredStations;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Search Bar ───
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2EBE2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    Icons.search_rounded,
                    color: Color(0xFF5B7062),
                    size: 22,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {});
                    },
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: Color(0xFF16201A),
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search station or location...',
                      hintStyle: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.5,
                        color: Color(0xFF8A9A8E),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F7F3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: Color(0xFF006C49),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ─── Segmented Toggle: [ List | Map ] ───
          _buildSegmentedToggle(),
          const SizedBox(height: 14),

          // ─── Filter Chips Row ───
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_filters.length, (index) {
                final isSelected = _selectedFilterIndex == index;
                return Padding(
                  padding: EdgeInsets.only(
                    right: index == _filters.length - 1 ? 0 : 8,
                  ),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedFilterIndex = index;
                      });
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF16201A) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF16201A)
                              : const Color(0xFFE2EBE2),
                        ),
                      ),
                      child: Text(
                        _filters[index],
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : const Color(0xFF6B7E72),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),

          // ─── Section Header: 28 Charging Stations Near You ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${displayedStations.length == _stationsData.length ? '28' : displayedStations.length} Charging Stations Near You',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF16201A),
                ),
              ),
              Row(
                children: const [
                  Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF8A9A8E)),
                  SizedBox(width: 4),
                  Text(
                    'Updated 2 mins ago',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.5,
                      color: Color(0xFF8A9A8E),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ─── Station Cards Feed ───
          if (displayedStations.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: const Text(
                'No charging stations found matching your criteria.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: Color(0xFF8A9A8E),
                ),
              ),
            )
          else
            ...List.generate(displayedStations.length, (index) {
              final station = displayedStations[index];
              return _buildStationCard(station, index);
            }),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // ─── MAP VIEW (Screenshot 2: Interactive Map Screen) ─────────
  // ─────────────────────────────────────────────────────────────
  Widget _buildMapView() {
    final selectedStation = _stationsData[_safeIndex];

    return Stack(
      children: [
        // ─── Fullscreen FlutterMap Surface ───
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _currentLocation ?? const LatLng(22.6500, 71.8000),
            initialZoom: _currentLocation != null ? 13.5 : 8.2,
            onMapReady: () {
              if (mounted) {
                setState(() {
                  _isMapReady = true;
                });
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.ev_charging',
              fallbackUrl: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            ),
            MarkerLayer(
              markers: [
                if (_currentLocation != null)
                  Marker(
                    point: _currentLocation!,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ...List.generate(_stationsData.length, (index) {
                final st = _stationsData[index];
                final isSelected = _safeIndex == index;
                final isAvail = st['isAvailable'] == true;

                return Marker(
                  point: st['point'] as LatLng,
                  width: isSelected ? 50 : 42,
                  height: isSelected ? 50 : 42,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedStationIndex = index;
                      });
                      _safeMapMove(st['point'] as LatLng, 14.0);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isAvail
                            ? (isSelected ? const Color(0xFF006C49) : const Color(0xFF10B981))
                            : const Color(0xFFEF4444),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: isSelected ? 3.5 : 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.bolt,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                );
              }),
              ],
            ),
          ],
        ),

        // ─── Top Control Overlays (Segmented Toggle + Floating Search) ───
        Positioned(
          top: 12,
          left: 16,
          right: 16,
          child: Column(
            children: [
              // Segmented Toggle
              _buildSegmentedToggle(),
              const SizedBox(height: 10),

              // Floating Search Bar
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2EBE2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(
                        Icons.search_rounded,
                        color: Color(0xFF5B7062),
                        size: 22,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {});
                        },
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: Color(0xFF16201A),
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search Station...',
                          hintStyle: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13.5,
                            color: Color(0xFF8A9A8E),
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F7F3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: Color(0xFF006C49),
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ─── Floating Recenter GPS Button ───
        Positioned(
          right: 16,
          bottom: 220,
          child: FloatingActionButton.small(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF006C49),
            elevation: 4,
            onPressed: () async {
              final pos = await LocationService.getCurrentLocation();
              if (pos != null && mounted) {
                setState(() => _currentLocation = pos);
                _safeMapMove(pos, 14.5);
                _loadStations();
              } else if (_currentLocation != null) {
                _safeMapMove(_currentLocation!, 14.5);
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enable GPS / location permission.')),
                );
              }
            },
            child: const Icon(Icons.my_location_rounded),
          ),
        ),

        // ─── Bottom Floating Station Preview Card (Screenshot 2) ───
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2EBE2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Thumbnail
                    StationBanner(
                      imagePath: (selectedStation['image'] ?? 'assets/images/ev_station_banner.png') as String,
                      width: 80,
                      height: 72,
                      borderRadius: BorderRadius.circular(12),
                      isFavoriteVisible: false,
                    ),
                    const SizedBox(width: 12),

                    // Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${selectedStation['name']} • ${selectedStation['distance']}',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF16201A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            (selectedStation['address'] ?? '') as String,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: Color(0xFF6B7E72),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${selectedStation['rating']}',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF16201A),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${selectedStation['chargers']} | ${selectedStation['price']}',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF006C49),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Navigate & START CHARGING Buttons
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => NavigationScreen(
                                  stationName: (selectedStation['name'] ?? '') as String,
                                  stationAddress: (selectedStation['address'] ?? '') as String,
                                  destination: selectedStation['point'] as LatLng,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.navigation_outlined, size: 17),
                          label: const Text(
                            'Navigate',
                            style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF16201A),
                            side: const BorderSide(color: Color(0xFFD6E2D8)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StationDetailScreen(
                                  stationId: (selectedStation['id'] as int?) ?? 1,
                                  stationName: selectedStation['name'] as String,
                                  rating: selectedStation['rating'] as String,
                                  reviewsCount: (selectedStation['reviewsCount'] ?? '0') as String,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF006C49),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'START CHARGING',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  // ─── SEGMENTED TOGGLE: [ ≡ List | 🗺 Map ] ───────────────────
  // ─────────────────────────────────────────────────────────────
  Widget _buildSegmentedToggle() {
    return Container(
      height: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2EBE2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // List Option
          Expanded(
            child: InkWell(
              onTap: () {
                if (_isMapView) {
                  setState(() {
                    _isMapView = false;
                  });
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: !_isMapView ? const Color(0xFFF3F7F3) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: !_isMapView
                      ? Border.all(color: const Color(0xFFD6E2D8))
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.format_list_bulleted_rounded,
                      size: 16,
                      color: !_isMapView
                          ? const Color(0xFF006C49)
                          : const Color(0xFF6B7E72),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'List',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: !_isMapView ? FontWeight.w700 : FontWeight.w500,
                        color: !_isMapView
                            ? const Color(0xFF006C49)
                            : const Color(0xFF6B7E72),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Map Option
          Expanded(
            child: InkWell(
              onTap: () {
                if (!_isMapView) {
                  setState(() {
                    _isMapView = true;
                  });
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _isMapView ? const Color(0xFFF3F7F3) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: _isMapView
                      ? Border.all(color: const Color(0xFFD6E2D8))
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.map_rounded,
                      size: 16,
                      color: _isMapView
                          ? const Color(0xFF006C49)
                          : const Color(0xFF6B7E72),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Map',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: _isMapView ? FontWeight.w700 : FontWeight.w500,
                        color: _isMapView
                            ? const Color(0xFF006C49)
                            : const Color(0xFF6B7E72),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // ─── STATION CARD (Screenshot 3 Feed Item) ───────────────────
  // ─────────────────────────────────────────────────────────────
  Widget _buildStationCard(Map<String, dynamic> station, int index) {
    final isFav = _favoriteIndices.contains(index);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EBE2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner with badge and favorite button
          Stack(
            children: [
              StationBanner(
                imagePath: (station['image'] ?? 'assets/images/ev_station_banner.png') as String,
                height: 150,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                isFavoriteVisible: false,
              ),
              // Top Left Badge (e.g. DC Fast • CCS2)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt, color: Color(0xFF10B981), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        (station['typeBadge'] ?? '') as String,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Top Right Favorite Button
              Positioned(
                top: 10,
                right: 10,
                child: InkWell(
                  onTap: () async {
                    final stationId = int.tryParse('${station['id'] ?? 0}') ?? 0;
                    setState(() {
                      if (isFav) {
                        _favoriteIndices.remove(index);
                      } else {
                        _favoriteIndices.add(index);
                      }
                    });
                    if (stationId > 0) {
                      try {
                        await ApiService.toggleFavorite(SessionManager.userId, stationId);
                      } catch (_) {}
                    }
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFav ? const Color(0xFFEF4444) : const Color(0xFF16201A),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title & Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        (station['name'] ?? '') as String,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16201A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F7EE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            (station['status'] ?? 'Open') as String,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF006C49),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Rating, Distance & Price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 3),
                        Text(
                          '${station['rating']} (${station['reviewsCount'] ?? '300'})',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16201A),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          '•',
                          style: TextStyle(color: Color(0xFF8A9A8E)),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          (station['distance'] ?? '') as String,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12.5,
                            color: Color(0xFF6B7E72),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      (station['price'] ?? '') as String,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF006C49),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Available Chargers
                Row(
                  children: [
                    const Icon(Icons.ev_station_outlined, size: 16, color: Color(0xFF6B7E72)),
                    const SizedBox(width: 6),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          color: Color(0xFF6B7E72),
                        ),
                        children: [
                          const TextSpan(text: 'Available Chargers: '),
                          TextSpan(
                            text: (station['chargers'] ?? '') as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF16201A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Action Buttons: Navigate, View Details & Book Now
                Row(
                  children: [
                    SizedBox(
                      height: 40,
                      width: 44,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NavigationScreen(
                                stationName: (station['name'] ?? '') as String,
                                stationAddress: (station['address'] ?? '') as String,
                                destination: station['point'] as LatLng,
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: const Color(0xFF006C49),
                          side: const BorderSide(color: Color(0xFF006C49)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Icon(Icons.navigation_outlined, size: 18),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // View Details Button
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StationDetailScreen(
                                  stationId: (station['id'] as int?) ?? 1,
                                  stationName: (station['name'] ?? '') as String,
                                  rating: (station['rating'] ?? '4.8') as String,
                                  reviewsCount: (station['reviewsCount'] ?? '0') as String,
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFD6E2D8)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'View Details',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF16201A),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Book Now Button
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookSlotScreen(
                                  stationId: int.tryParse('${station['id'] ?? 1}') ?? 1,
                                  stationName: (station['name'] ?? '') as String,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF006C49),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Book Now',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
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
  }
}
