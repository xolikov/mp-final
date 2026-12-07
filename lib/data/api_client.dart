import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/auth_models.dart';
import '../models/barber.dart';
import '../models/booking.dart';
import '../models/review.dart';
import '../models/slot.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    String? baseUrl,
    http.Client? client,
    this.onUnauthorized,
  })  : _baseUrl = baseUrl ?? defaultBaseUrl(),
        _client = client ?? http.Client();

  String _baseUrl;
  final http.Client _client;
  final void Function()? onUnauthorized;
  String? _token;

  String get baseUrl => _baseUrl;
  String? get token => _token;

  static String defaultBaseUrl() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  void setBaseUrl(String url) {
    var cleaned = url.trim();
    if (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    _baseUrl = cleaned.isEmpty ? defaultBaseUrl() : cleaned;
  }

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
        if (_token != null && _token!.isNotEmpty) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    bool triggerAuthCallback = true,
  }) async {
    var uri = Uri.parse('$_baseUrl$path');
    if (query != null) {
      final params = <String, String>{};
      query.forEach((k, v) {
        if (v != null && v.toString().isNotEmpty) {
          params[k] = '$v';
        }
      });
      if (params.isNotEmpty) {
        uri = uri.replace(queryParameters: params);
      }
    }

    try {
      final request = http.Request(method, uri)..headers.addAll(_headers);
      if (body != null) {
        request.body = jsonEncode(body);
      }

      final streamed = await _client.send(request).timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamed);
      final text = utf8.decode(response.bodyBytes);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return text.isEmpty ? null : jsonDecode(text);
      }
      if (response.statusCode == 401 && triggerAuthCallback) {
        onUnauthorized?.call();
      }
      throw ApiException.fromResponse(response.statusCode, text);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(0, 'Server javob bermadi, qayta urinib ko\'ring');
    } on http.ClientException {
      throw ApiException(0, 'Serverga ulanib bo\'lmadi, tarmoqni tekshiring');
    } on FormatException {
      throw ApiException(0, 'Serverdan noto\'g\'ri javob keldi');
    }
  }

  Future<AuthResult> register({
    required String fullName,
    required String phone,
    required String password,
  }) async {
    final data = await _send(
      'POST',
      '/api/auth/register',
      triggerAuthCallback: false,
      body: {
        'fullName': fullName,
        'phone': phone,
        'password': password,
      },
    ) as Map<String, dynamic>;
    return AuthResult.fromJson(data);
  }

  Future<AuthResult> login({
    required String phone,
    required String password,
  }) async {
    final data = await _send(
      'POST',
      '/api/auth/login',
      triggerAuthCallback: false,
      body: {
        'phone': phone,
        'password': password,
      },
    ) as Map<String, dynamic>;
    return AuthResult.fromJson(data);
  }

  Future<AppUser> me() async {
    final data = await _send('GET', '/api/users/me') as Map<String, dynamic>;
    return AppUser.fromJson(data);
  }

  Future<AppUser> updateName(String fullName) async {
    final data = await _send(
      'PUT',
      '/api/users/me',
      body: {'fullName': fullName},
    ) as Map<String, dynamic>;
    return AppUser.fromJson(data);
  }

  Future<List<String>> districts() async {
    final data = await _send('GET', '/api/districts') as List;
    return data.map((e) => e.toString()).toList();
  }

  Future<List<BarberSummary>> barbers({
    String? district,
    String? q,
    String sort = 'rating',
  }) async {
    final data = await _send(
      'GET',
      '/api/barbers',
      query: {'district': district, 'q': q, 'sort': sort},
    ) as List;
    return data
        .map((e) => BarberSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<BarberDetail> barber(int id) async {
    final data = await _send('GET', '/api/barbers/$id') as Map<String, dynamic>;
    return BarberDetail.fromJson(data);
  }

  Future<DaySlots> slots(
    int barberId,
    DateTime date,
    List<int> serviceIds,
  ) async {
    final data = await _send(
      'GET',
      '/api/barbers/$barberId/slots',
      query: {
        'date': formatDate(date),
        if (serviceIds.isNotEmpty) 'serviceIds': serviceIds.join(','),
      },
    ) as Map<String, dynamic>;
    return DaySlots.fromJson(data);
  }

  Future<List<Review>> barberReviews(int barberId) async {
    final data = await _send('GET', '/api/barbers/$barberId/reviews') as List;
    return data
        .map((e) => Review.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Booking> createBooking({
    required int barberId,
    required List<int> serviceIds,
    required DateTime date,
    required String slotTime,
    required String clientName,
    required String clientPhone,
    String? notes,
  }) async {
    final data = await _send(
      'POST',
      '/api/bookings',
      body: {
        'barberId': barberId,
        'serviceIds': serviceIds,
        'date': formatDate(date),
        'slotTime': slotTime,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'notes': notes,
      },
    ) as Map<String, dynamic>;
    return Booking.fromJson(data);
  }

  Future<List<Booking>> myBookings({String scope = 'all'}) async {
    final data = await _send(
      'GET',
      '/api/bookings/my',
      query: {'scope': scope},
    ) as List;
    return data
        .map((e) => Booking.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Booking> booking(int id) async {
    final data = await _send('GET', '/api/bookings/$id') as Map<String, dynamic>;
    return Booking.fromJson(data);
  }

  Future<Booking> cancelBooking(int id) async {
    final data =
        await _send('PATCH', '/api/bookings/$id/cancel') as Map<String, dynamic>;
    return Booking.fromJson(data);
  }

  Future<Review> reviewBooking(int id, int rating, String? comment) async {
    final data = await _send(
      'POST',
      '/api/bookings/$id/review',
      body: {'rating': rating, 'comment': comment},
    ) as Map<String, dynamic>;
    return Review.fromJson(data);
  }

  static String formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}
