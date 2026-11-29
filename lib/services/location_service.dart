import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteResult {
  final List<LatLng> points;
  final double distanceKm;
  final int durationMinutes;
  final String nextInstruction;

  RouteResult({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
    required this.nextInstruction,
  });
}

class LocationService {
  static Future<LatLng?> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }
      if (permission == LocationPermission.deniedForever) return null;

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  static Stream<LatLng> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).map((pos) => LatLng(pos.latitude, pos.longitude));
  }

  static double distanceKm(LatLng from, LatLng to) {
    final meters = Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
    return meters / 1000.0;
  }

  static String formatDistance(LatLng from, LatLng to) {
    final km = distanceKm(from, to);
    if (km < 1.0) {
      return '${(km * 1000).round()} m away';
    }
    return '${km.toStringAsFixed(1)} km away';
  }

  static Future<RouteResult> fetchDrivingRoute(LatLng origin, LatLng destination) async {
    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}'
        '?overview=full&geometries=geojson&steps=true',
      );
      final res = await http.get(url).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final routes = data['routes'] as List?;
        if (routes != null && routes.isNotEmpty) {
          final route = routes[0] as Map<String, dynamic>;
          final coords = (route['geometry']['coordinates'] as List)
              .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
              .toList();
          final distKm = ((route['distance'] as num).toDouble()) / 1000.0;
          final durMins = (((route['duration'] as num).toDouble()) / 60.0).ceil();

          String instruction = 'Follow highlighted route to destination';
          final legs = route['legs'] as List?;
          if (legs != null && legs.isNotEmpty) {
            final steps = legs[0]['steps'] as List?;
            if (steps != null && steps.isNotEmpty) {
              final step = steps.length > 1 ? steps[1] : steps[0];
              final maneuver = step['maneuver']?['type']?.toString() ?? 'Head';
              final modifier = step['maneuver']?['modifier']?.toString() ?? '';
              final road = step['name']?.toString() ?? '';
              instruction = [
                maneuver[0].toUpperCase() + maneuver.substring(1),
                if (modifier.isNotEmpty) modifier,
                if (road.isNotEmpty) 'onto $road',
              ].join(' ');
            }
          }

          return RouteResult(
            points: coords,
            distanceKm: distKm,
            durationMinutes: durMins < 1 ? 1 : durMins,
            nextInstruction: instruction,
          );
        }
      }
    } catch (_) {}

    // Fallback direct line if OSRM is unreachable
    final fallbackKm = distanceKm(origin, destination);
    final fallbackMins = ((fallbackKm / 40.0) * 60).ceil();
    return RouteResult(
      points: [origin, destination],
      distanceKm: fallbackKm,
      durationMinutes: fallbackMins < 1 ? 1 : fallbackMins,
      nextInstruction: 'Head towards destination',
    );
  }
}
