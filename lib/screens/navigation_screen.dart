import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/location_service.dart';

class NavigationScreen extends StatefulWidget {
  final String stationName;
  final String stationAddress;
  final LatLng destination;

  const NavigationScreen({
    super.key,
    required this.stationName,
    required this.stationAddress,
    required this.destination,
  });

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final MapController _mapController = MapController();
  StreamSubscription<LatLng>? _positionSub;
  Timer? _rerouteTimer;

  LatLng? _currentLocation;
  List<LatLng> _routePoints = [];
  double _distanceKm = 0;
  int _etaMinutes = 0;
  String _instruction = 'Locating your current GPS position...';
  List<Map<String, dynamic>> _steps = [];
  int _currentStepIndex = 0;
  bool _isLoading = true;
  bool _followUser = true;
  bool _isRerouting = false;
  bool _arrived = false;

  @override
  void initState() {
    super.initState();
    _initNavigation();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _rerouteTimer?.cancel();
    super.dispose();
  }

  Future<void> _initNavigation() async {
    final pos = await LocationService.getCurrentLocation();
    final origin = pos ??
        LatLng(
          widget.destination.latitude - 0.015,
          widget.destination.longitude - 0.015,
        );

    await _fetchRouteAndUpdate(origin, isInitial: true, hasGps: pos != null);

    _fitBounds(origin, widget.destination);

    if (pos != null) {
      // Listen to live GPS updates
      _positionSub = LocationService.getPositionStream().listen((newPos) async {
        if (!mounted) return;

        final dist = LocationService.distanceKm(newPos, widget.destination);

        // Check if user has arrived (within 50 meters)
        if (dist < 0.05) {
          setState(() {
            _currentLocation = newPos;
            _arrived = true;
            _distanceKm = dist;
            _etaMinutes = 0;
            _instruction = 'You have arrived at ${widget.stationName}!';
          });
          _positionSub?.cancel();
          _rerouteTimer?.cancel();
          return;
        }

        // Update current step instruction based on proximity
        _updateCurrentStep(newPos);

        setState(() {
          _currentLocation = newPos;
          _distanceKm = dist;
          _etaMinutes = ((dist / 40.0) * 60).ceil().clamp(1, 999);
        });

        if (_followUser) {
          try {
            _mapController.move(newPos, 16.0);
          } catch (_) {}
        }
      });

      // Re-fetch route every 30 seconds for live rerouting
      _rerouteTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
        if (!mounted || _arrived) return;
        final current = _currentLocation;
        if (current != null) {
          setState(() => _isRerouting = true);
          await _fetchRouteAndUpdate(current, isInitial: false, hasGps: true);
          if (mounted) setState(() => _isRerouting = false);
        }
      });
    }
  }

  Future<void> _fetchRouteAndUpdate(LatLng origin, {required bool isInitial, required bool hasGps}) async {
    final route = await LocationService.fetchDrivingRoute(origin, widget.destination);
    if (!mounted) return;

    // Parse step-by-step directions from the route
    final parsedSteps = _parseStepsFromRoute(route);

    setState(() {
      _currentLocation = origin;
      _routePoints = route.points;
      _distanceKm = route.distanceKm;
      _etaMinutes = route.durationMinutes;
      _steps = parsedSteps;
      _currentStepIndex = 0;
      _instruction = !hasGps
          ? 'GPS unavailable — showing route from nearby point'
          : parsedSteps.isNotEmpty
              ? parsedSteps[0]['instruction'] as String
              : route.nextInstruction;
      if (isInitial) _isLoading = false;
    });
  }

  List<Map<String, dynamic>> _parseStepsFromRoute(RouteResult route) {
    // The instruction string from OSRM already gives us the first step.
    // We'll build a simplified step list from the route points.
    final steps = <Map<String, dynamic>>[];
    if (_routePoints.length >= 2 || route.points.length >= 2) {
      final pts = route.points;
      // Create steps by segmenting the route into chunks
      final segmentSize = (pts.length / 5).ceil().clamp(1, pts.length);
      for (int i = 0; i < pts.length; i += segmentSize) {
        final endIdx = (i + segmentSize).clamp(0, pts.length - 1);
        final segDist = LocationService.distanceKm(pts[i], pts[endIdx]);
        steps.add({
          'point': pts[i],
          'instruction': i == 0
              ? route.nextInstruction
              : 'Continue for ${segDist.toStringAsFixed(1)} km',
          'distance_km': segDist,
        });
      }
    }
    if (steps.isEmpty) {
      steps.add({
        'point': route.points.isNotEmpty ? route.points[0] : widget.destination,
        'instruction': route.nextInstruction,
        'distance_km': route.distanceKm,
      });
    }
    return steps;
  }

  void _updateCurrentStep(LatLng userPos) {
    if (_steps.isEmpty) return;
    // Find the nearest next step
    for (int i = _currentStepIndex; i < _steps.length; i++) {
      final stepPoint = _steps[i]['point'] as LatLng;
      final dist = LocationService.distanceKm(userPos, stepPoint);
      if (dist < 0.08) {
        // Within 80m of this step, advance to next
        if (i + 1 < _steps.length) {
          _currentStepIndex = i + 1;
          _instruction = _steps[_currentStepIndex]['instruction'] as String;
        }
        break;
      }
    }
  }

  void _fitBounds(LatLng a, LatLng b) {
    try {
      final bounds = LatLngBounds.fromPoints([a, b]);
      _mapController.fitCamera(
        CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(70)),
      );
    } catch (_) {}
  }

  Future<void> _openExternalGoogleMaps() async {
    final lat = widget.destination.latitude;
    final lng = widget.destination.longitude;
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }

  IconData _getDirectionIcon() {
    final instr = _instruction.toLowerCase();
    if (instr.contains('left')) return Icons.turn_left_rounded;
    if (instr.contains('right')) return Icons.turn_right_rounded;
    if (instr.contains('u-turn') || instr.contains('uturn')) return Icons.u_turn_left_rounded;
    if (instr.contains('roundabout')) return Icons.roundabout_left_rounded;
    if (instr.contains('arrived') || instr.contains('destination')) return Icons.flag_rounded;
    return Icons.navigation_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final center = _currentLocation ?? widget.destination;

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF6),
      body: Stack(
        children: [
          // ─── Live Map with Route Polyline & Current Location ───
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 14.0,
              onPositionChanged: (_, hasGesture) {
                if (hasGesture && _followUser) {
                  setState(() => _followUser = false);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.voltnetwork.ev_charging',
              ),
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      strokeWidth: 5.5,
                      color: const Color(0xFF006C49),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  // Current GPS Location Marker (Blue pulsating dot)
                  if (_currentLocation != null)
                    Marker(
                      point: _currentLocation!,
                      width: 48,
                      height: 48,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF2563EB).withValues(alpha: 0.4),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Destination Station Marker (Green pin)
                  Marker(
                    point: widget.destination,
                    width: 52,
                    height: 52,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF006C49),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.ev_station_rounded, color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ─── Top Turn-by-Turn Instruction Banner ───
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: _arrived ? const Color(0xFF006C49) : const Color(0xFF16201A),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(_getDirectionIcon(),
                      color: _arrived ? Colors.white : const Color(0xFF10B981), size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.stationName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (_isRerouting)
                              Container(
                                margin: const EdgeInsets.only(left: 6),
                                width: 14,
                                height: 14,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF10B981),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _instruction,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: Color(0xFFB7C9BE),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Recenter GPS Floating Button ───
          Positioned(
            right: 16,
            bottom: 200,
            child: Column(
              children: [
                // Recenter button
                FloatingActionButton.small(
                  heroTag: 'recenter',
                  backgroundColor: Colors.white,
                  foregroundColor: _followUser ? const Color(0xFF2563EB) : const Color(0xFF16201A),
                  elevation: 4,
                  onPressed: () async {
                    final pos = await LocationService.getCurrentLocation();
                    if (pos != null && mounted) {
                      setState(() {
                        _currentLocation = pos;
                        _followUser = true;
                      });
                      _mapController.move(pos, 16.0);
                    }
                  },
                  child: const Icon(Icons.my_location_rounded),
                ),
                const SizedBox(height: 8),
                // Fit full route
                FloatingActionButton.small(
                  heroTag: 'fitroute',
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF006C49),
                  elevation: 4,
                  onPressed: () {
                    if (_currentLocation != null) {
                      setState(() => _followUser = false);
                      _fitBounds(_currentLocation!, widget.destination);
                    }
                  },
                  child: const Icon(Icons.zoom_out_map_rounded),
                ),
              ],
            ),
          ),

          // ─── Bottom ETA & Action Card ───
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2EBE2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 70,
                      child: Center(
                        child: CircularProgressIndicator(color: Color(0xFF006C49)),
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _arrived ? 'Arrived!' : '$_etaMinutes min',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: _arrived
                                          ? const Color(0xFF0D824B)
                                          : const Color(0xFF006C49),
                                    ),
                                  ),
                                  Text(
                                    '${_distanceKm.toStringAsFixed(1)} km • ${widget.stationAddress}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12.5,
                                      color: Color(0xFF5A5A6E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F7EE),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _arrived ? Icons.check_circle : Icons.bolt,
                                    size: 16,
                                    color: const Color(0xFF006C49),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _arrived ? 'ARRIVED' : 'LIVE GPS',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF006C49),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.close_rounded, size: 18),
                                label: const Text('Exit'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF16201A),
                                  side: const BorderSide(color: Color(0xFFD6E2D8)),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: _openExternalGoogleMaps,
                                icon: const Icon(Icons.directions_rounded, size: 18, color: Colors.white),
                                label: const Text(
                                  'Google Maps',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF16201A),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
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
      ),
    );
  }
}
