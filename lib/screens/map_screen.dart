import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/kinetic_design_system.dart';
import 'station_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool _isMapView = false;
  String _sortBy = 'Distance';

  final List<Marker> _markers = [
    Marker(
      point: const LatLng(22.3082, 70.8007),
      width: 40,
      height: 40,
      child: const Icon(Icons.location_on, color: KineticColors.primary, size: 40),
    ),
    Marker(
    point: const LatLng(22.3082, 70.8007),
      width: 40,
      height: 40,
      child: const Icon(Icons.location_on, color: Colors.red, size: 40),
    ),
    Marker(
      point: const LatLng(22.3082, 70.8007),
      width: 40,
      height: 40,
      child: const Icon(Icons.location_on, color: KineticColors.primary, size: 40),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KineticColors.background,
      floatingActionButton: _isMapView ? null : FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF4A5568),
        child: const Icon(Icons.filter_list, color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopSection(),
            _buildToggleBar(),
            _buildFiltersSection(),
            Expanded(
              child: _isMapView ? _buildMapView() : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  _buildChargerCard(
                    context: context,
                    title: 'Evergreen Hub • Level 3',
                    distance: '0.8 miles away • Central Park S',
                    price: '\$0.42/kWh',
                    availableCount: '4/8 Available',
                    isAvailable: true,
                    tags: ['FAST'],
                    plugs: ['CCS (150kW)', 'CHAdeMO'],
                    isNavigateEnabled: true,
                  ),
                  const SizedBox(height: 12),
                  _buildChargerCard(
                    context: context,
                    title: 'Tesla Supercharger',
                    distance: '1.4 miles away • Union Square',
                    price: '\$0.58/kWh',
                    availableCount: '0/12 Available',
                    isAvailable: false,
                    tags: ['HIGH SPEED'],
                    plugs: ['NACS (250kW)'],
                    isNavigateEnabled: false,
                    isHighSpeed: true,
                  ),
                  const SizedBox(height: 12),
                  _buildChargerCard(
                    context: context,
                    title: 'Municipal Free Charge',
                    distance: '2.1 miles away • Library Plaza',
                    price: 'FREE',
                    availableCount: '1/2 Available',
                    isAvailable: true,
                    tags: ['ECO'],
                    plugs: ['J1772 (7kW)'],
                    isNavigateEnabled: true,
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(height: 12),
                  _buildChargerCard(
                    context: context,
                    title: 'Whole Foods Market',
                    distance: '3.5 miles away • Columbus Circle',
                    price: '\$0.35/kWh',
                    availableCount: '2/4 Available',
                    isAvailable: true,
                    tags: ['FAST'],
                    plugs: ['CCS (50kW)'],
                    isNavigateEnabled: true,
                  ),
                  const SizedBox(height: 80), // Padding for bottom nav and FAB
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: KineticColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: KineticColors.surfaceVariant),
        ),
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isMapView = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: !_isMapView ? KineticColors.primary.withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.list, size: 18, color: !_isMapView ? KineticColors.primary : KineticColors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Text(
                        'List',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: !_isMapView ? FontWeight.w700 : FontWeight.w500,
                          color: !_isMapView ? KineticColors.primary : KineticColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isMapView = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: _isMapView ? KineticColors.primary.withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map, size: 18, color: _isMapView ? KineticColors.primary : KineticColors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Text(
                        'Map',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: _isMapView ? FontWeight.w700 : FontWeight.w500,
                          color: _isMapView ? KineticColors.primary : KineticColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapView() {
    return FlutterMap(
      options: const MapOptions(
        initialCenter: LatLng(40.7580, -73.9855), // NY center
        initialZoom: 12.5,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.ev_charging',
        ),
        MarkerLayer(markers: _markers),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution(
              'OpenStreetMap contributors',
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTopSection() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            KineticColors.primary.withOpacity(0.1),
            KineticColors.background,
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.bolt,
                    color: KineticColors.primary,
                    size: 26,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'VoltNetwork',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 20.0,
                      fontWeight: FontWeight.w800,
                      color: KineticColors.primary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              const Icon(
                Icons.notifications_none,
                color: KineticColors.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: KineticColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: KineticColors.surfaceVariant.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: KineticColors.onSurfaceVariant.withOpacity(0.6), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Search stations or zip code...',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.0,
                      color: KineticColors.onSurfaceVariant.withOpacity(0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Icon(Icons.sort, size: 16, color: KineticColors.onSurfaceVariant),
                const SizedBox(width: 8),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _sortBy,
                    icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: KineticColors.onSurfaceVariant),
                    isDense: true,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: KineticColors.onSurfaceVariant,
                      letterSpacing: 0.5,
                    ),
                    items: ['Distance', 'Price', 'Availability'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text('SORT BY: ${value.toUpperCase()}'),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _sortBy = newValue;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    bool isSelected = false,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? KineticColors.primary : KineticColors.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : KineticColors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.0,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : KineticColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChargerCard({
    required BuildContext context,
    required String title,
    required String distance,
    required String price,
    required String availableCount,
    required bool isAvailable,
    required List<String> tags,
    required List<String> plugs,
    required bool isNavigateEnabled,
    bool isHighSpeed = false,
  }) {
    final statusColor = isAvailable ? KineticColors.primary : Colors.red;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StationDetailScreen(stationName: title),
          ),
        );
      },
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KineticColors.surfaceVariant.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16.0,
                        fontWeight: FontWeight.w700,
                        color: KineticColors.onSurface,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 14, color: KineticColors.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            distance,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12.0,
                              color: KineticColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      if (tags.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: isHighSpeed 
                                ? Colors.red.withOpacity(0.1) 
                                : KineticColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            tags.first,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10.0,
                              fontWeight: FontWeight.w700,
                              color: isHighSpeed ? Colors.red : KineticColors.primary,
                            ),
                          ),
                        ),
                      Text(
                        price,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.0,
                          fontWeight: FontWeight.w700,
                          color: KineticColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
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
                        availableCount,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.0,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: plugs.map((plug) => Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: KineticColors.surfaceVariant.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.ev_station, size: 12, color: KineticColors.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                        plug,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.0,
                          color: KineticColors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isNavigateEnabled ? KineticColors.primary : const Color(0xFF4A5568),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.directions,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    ));
  }

  // Map toggle card removed

}
