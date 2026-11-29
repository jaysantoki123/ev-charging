import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'session_manager.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiService {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  static Map<String, String> get _headers {
    final token = SessionManager.token;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _handleResponse(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw ApiException('Unexpected server response (${response.statusCode})', response.statusCode);
    }

    if (decoded is Map<String, dynamic>) {
      if (decoded['success'] == true) {
        return decoded['data'];
      }
      throw ApiException(decoded['message']?.toString() ?? 'Request failed', response.statusCode);
    }
    throw ApiException('Invalid response format', response.statusCode);
  }

  static Future<String?> _refreshAuthToken() async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/auth/token'),
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode({
              'user_id': SessionManager.userId,
              'email': SessionManager.userEmail,
            }),
          )
          .timeout(const Duration(seconds: 8));

      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      if (decoded['success'] == true && decoded['token'] != null) {
        final newToken = decoded['token'].toString();
        await SessionManager.saveToken(newToken);
        return newToken;
      }
    } catch (_) {}
    return null;
  }

  static Future<dynamic> get(String path) async {
    http.Response res;
    try {
      res = await http
          .get(Uri.parse('$baseUrl$path'), headers: _headers)
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw ApiException('Could not connect to server: $e');
    }

    // Auto-refresh token on 401 expired token
    if (res.statusCode == 401 && SessionManager.currentUser != null) {
      final newToken = await _refreshAuthToken();
      if (newToken != null) {
        res = await http
            .get(Uri.parse('$baseUrl$path'), headers: _headers)
            .timeout(const Duration(seconds: 10));
      }
    }

    return _handleResponse(res);
  }

  static Future<dynamic> post(String path, Map<String, dynamic> body) async {
    http.Response res;
    try {
      res = await http
          .post(Uri.parse('$baseUrl$path'), headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw ApiException('Could not connect to server: $e');
    }

    if (res.statusCode == 401 && SessionManager.currentUser != null && !path.contains('/auth/login')) {
      final newToken = await _refreshAuthToken();
      if (newToken != null) {
        res = await http
            .post(Uri.parse('$baseUrl$path'), headers: _headers, body: jsonEncode(body))
            .timeout(const Duration(seconds: 10));
      }
    }

    return _handleResponse(res);
  }

  static Future<dynamic> put(String path, Map<String, dynamic> body) async {
    http.Response res;
    try {
      res = await http
          .put(Uri.parse('$baseUrl$path'), headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw ApiException('Could not connect to server: $e');
    }

    if (res.statusCode == 401 && SessionManager.currentUser != null) {
      final newToken = await _refreshAuthToken();
      if (newToken != null) {
        res = await http
            .put(Uri.parse('$baseUrl$path'), headers: _headers, body: jsonEncode(body))
            .timeout(const Duration(seconds: 10));
      }
    }

    return _handleResponse(res);
  }

  static Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    http.Response res;
    try {
      res = await http
          .patch(Uri.parse('$baseUrl$path'), headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw ApiException('Could not connect to server: $e');
    }

    if (res.statusCode == 401 && SessionManager.currentUser != null) {
      final newToken = await _refreshAuthToken();
      if (newToken != null) {
        res = await http
            .patch(Uri.parse('$baseUrl$path'), headers: _headers, body: jsonEncode(body))
            .timeout(const Duration(seconds: 10));
      }
    }

    return _handleResponse(res);
  }

  // ─── Auth ────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String? role,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: _headers,
          body: jsonEncode({
            'email': email,
            'password': password,
            if (role != null) 'role': role,
          }),
        )
        .timeout(const Duration(seconds: 10));

    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    if (decoded['success'] != true) {
      throw ApiException(decoded['message']?.toString() ?? 'Login failed', res.statusCode);
    }

    final token = decoded['token']?.toString();
    final user = Map<String, dynamic>.from(decoded['data']);
    if (token != null && token.isNotEmpty) {
      await SessionManager.saveUser(user, token: token);
    } else {
      await SessionManager.saveUser(user);
    }
    return user;
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? companyName,
    String? phone,
    String? vehicleName,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/auth/register'),
          headers: _headers,
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
            'role': role,
            if (companyName != null && companyName.isNotEmpty) 'company_name': companyName,
            if (phone != null && phone.isNotEmpty) 'phone': phone,
            if (vehicleName != null && vehicleName.isNotEmpty) 'vehicle_name': vehicleName,
          }),
        )
        .timeout(const Duration(seconds: 10));

    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    if (decoded['success'] != true) {
      throw ApiException(decoded['message']?.toString() ?? 'Registration failed', res.statusCode);
    }

    final token = decoded['token']?.toString();
    final user = Map<String, dynamic>.from(decoded['data']);
    if (token != null && token.isNotEmpty) {
      await SessionManager.saveUser(user, token: token);
    } else {
      await SessionManager.saveUser(user);
    }
    return user;
  }

  static Future<Map<String, dynamic>> getMe() async {
    final data = await get('/auth/me');
    return Map<String, dynamic>.from(data);
  }

  static Future<bool> verifyToken() async {
    try {
      final data = await get('/auth/verify-token');
      return data != null;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> refreshToken() async {
    return _refreshAuthToken();
  }

  static Future<Map<String, dynamic>> sendForgotPasswordOtp(String email) async {
    final data = await post('/auth/forgot-password', {'email': email});
    return Map<String, dynamic>.from(data);
  }

  static Future<void> verifyOtp({
    required String email,
    required String otp,
  }) async {
    await post('/auth/verify-otp', {'email': email, 'otp': otp});
  }

  static Future<void> resetPassword({
    required String email,
    required String newPassword,
    String? otp,
  }) async {
    await post('/auth/reset-password', {
      'email': email,
      'new_password': newPassword,
      if (otp != null && otp.isNotEmpty) 'otp': otp,
    });
  }

  static Future<Map<String, dynamic>> getUserProfile(int userId) async {
    final data = await get('/users/$userId');
    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> updateProfile({
    required int userId,
    required String name,
    required String phone,
    required String vehicleName,
    required String vehiclePlate,
    String? companyName,
  }) async {
    final data = await put('/users/$userId', {
      'name': name,
      'phone': phone,
      'vehicle_name': vehicleName,
      'vehicle_plate': vehiclePlate,
      if (companyName != null) 'company_name': companyName,
    });
    return Map<String, dynamic>.from(data);
  }

  // ─── Dashboard ───────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getDriverDashboard(int userId) async {
    final data = await get('/dashboard?role=driver&user_id=$userId');
    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> getOwnerDashboard(int ownerId) async {
    final data = await get('/dashboard?role=owner&user_id=$ownerId');
    return Map<String, dynamic>.from(data);
  }

  // ─── Stations ────────────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getStations({
    int? ownerId,
    int? userId,
    String? category,
    String? search,
  }) async {
    final params = <String, String>{};
    if (ownerId != null) params['owner_id'] = '$ownerId';
    if (userId != null) params['user_id'] = '$userId';
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (search != null && search.isNotEmpty) params['search'] = search;
    final query = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
    final data = await get('/stations$query');
    return List<Map<String, dynamic>>.from(
      (data as List).map((e) => Map<String, dynamic>.from(e)),
    );
  }

  static Future<Map<String, dynamic>> getStationDetail(int stationId) async {
    final data = await get('/stations/$stationId');
    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> createStation(Map<String, dynamic> body) async {
    final data = await post('/stations', body);
    return Map<String, dynamic>.from(data);
  }

  static Future<void> updateStation(int stationId, Map<String, dynamic> body) async {
    await put('/stations/$stationId', body);
  }

  static Future<bool> toggleFavorite(int userId, int stationId) async {
    final data = await post('/stations/favorite', {
      'user_id': userId,
      'station_id': stationId,
    });
    return data['is_favorite'] == true;
  }

  // ─── Chargers ────────────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getChargers({int? stationId, int? ownerId}) async {
    final params = <String, String>{};
    if (stationId != null) params['station_id'] = '$stationId';
    if (ownerId != null) params['owner_id'] = '$ownerId';
    final query = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}';
    final data = await get('/chargers$query');
    return List<Map<String, dynamic>>.from(
      (data as List).map((e) => Map<String, dynamic>.from(e)),
    );
  }

  static Future<Map<String, dynamic>> createCharger(Map<String, dynamic> body) async {
    final data = await post('/chargers', body);
    return Map<String, dynamic>.from(data);
  }

  static Future<void> updateCharger(int id, Map<String, dynamic> body) async {
    await put('/chargers/$id', body);
  }

  static Future<void> toggleChargerStatus({
    required int id,
    required bool isEnabled,
    String? status,
    String? disableReason,
  }) async {
    await patch('/chargers/$id/status', {
      'is_enabled': isEnabled,
      if (status != null) 'status': status,
      if (disableReason != null) 'disable_reason': disableReason,
    });
  }

  // ─── Bookings ────────────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getBookings({
    int? userId,
    int? ownerId,
    String? status,
  }) async {
    final params = <String, String>{};
    if (userId != null) params['user_id'] = '$userId';
    if (ownerId != null) params['owner_id'] = '$ownerId';
    if (status != null && status.isNotEmpty) params['status'] = status;
    final query = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
    final data = await get('/bookings$query');
    return List<Map<String, dynamic>>.from(
      (data as List).map((e) => Map<String, dynamic>.from(e)),
    );
  }

  static Future<Map<String, dynamic>> createBooking(Map<String, dynamic> body) async {
    final data = await post('/bookings', body);
    return Map<String, dynamic>.from(data);
  }

  static Future<void> updateBookingStatus(int bookingId, String status) async {
    await patch('/bookings/$bookingId/status', {'status': status});
  }

  // ─── Reviews ─────────────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getReviews({int? stationId, int? ownerId}) async {
    final params = <String, String>{};
    if (stationId != null) params['station_id'] = '$stationId';
    if (ownerId != null) params['owner_id'] = '$ownerId';
    final query = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}';
    final data = await get('/reviews$query');
    return List<Map<String, dynamic>>.from(
      (data as List).map((e) => Map<String, dynamic>.from(e)),
    );
  }

  static Future<void> createReview({
    required int stationId,
    required int userId,
    required int rating,
    required String comment,
  }) async {
    await post('/reviews', {
      'station_id': stationId,
      'user_id': userId,
      'rating': rating,
      'comment': comment,
    });
  }

  static Future<void> replyToReview(int reviewId, String reply) async {
    await post('/reviews/$reviewId/reply', {'owner_reply': reply});
  }

  // ─── Notifications ───────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getNotifications(int userId) async {
    final data = await get('/notifications?user_id=$userId');
    return List<Map<String, dynamic>>.from(
      (data as List).map((e) => Map<String, dynamic>.from(e)),
    );
  }

  static Future<void> markNotificationRead({int? notificationId, int? userId}) async {
    await post('/notifications/mark-read', {
      if (notificationId != null) 'notification_id': notificationId,
      if (userId != null) 'user_id': userId,
    });
  }
}
