import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _userKey = 'voltnetwork_current_user';
  static const String _tokenKey = 'voltnetwork_jwt_token';
  static Map<String, dynamic>? _currentUser;
  static String? _token;

  static Map<String, dynamic>? get currentUser => _currentUser;
  static String? get token => _token;
  static bool get hasValidToken => _token != null && _token!.trim().isNotEmpty;

  static int get userId => int.tryParse('${_currentUser?['id'] ?? 1}') ?? 1;
  static String get userName => '${_currentUser?['name'] ?? 'Ujjwal Ramani'}';
  static String get userEmail => '${_currentUser?['email'] ?? 'ujwal@mku.ac.in'}';
  static String get userPhone => '${_currentUser?['phone'] ?? '+91 98765 43210'}';
  static String get userRole => '${_currentUser?['role'] ?? 'driver'}';
  static String get companyName => '${_currentUser?['company_name'] ?? 'VoltHub Networks'}';
  static String get vehicleName => '${_currentUser?['vehicle_name'] ?? 'Tesla Model 3 Long Range'}';
  static String get vehiclePlate => '${_currentUser?['vehicle_plate'] ?? 'GJ-03-EV-8492'}';
  static int get batteryPercent => int.tryParse('${_currentUser?['battery_percent'] ?? 78}') ?? 78;
  static int get rangeKm => int.tryParse('${_currentUser?['range_km'] ?? 342}') ?? 342;
  static double get walletBalance => double.tryParse('${_currentUser?['wallet_balance'] ?? 1850.0}') ?? 1850.0;

  static Future<void> saveUser(Map<String, dynamic> user, {String? token}) async {
    _currentUser = Map<String, dynamic>.from(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(_currentUser));
    if (token != null && token.isNotEmpty) {
      _token = token;
      await prefs.setString(_tokenKey, token);
    }
  }

  static Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<Map<String, dynamic>?> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);
    if (savedToken != null && savedToken.isNotEmpty) {
      _token = savedToken;
    }
    if (_currentUser != null) return _currentUser;
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      _currentUser = jsonDecode(raw) as Map<String, dynamic>;
      return _currentUser;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    _currentUser = null;
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_tokenKey);
  }
}
