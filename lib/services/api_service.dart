import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// خطأ قادم من الـ API أو من الشبكة. [message] جاهزة للعرض للمستخدم.
class ApiException implements Exception {
  final int status;
  final String message;

  ApiException(this.status, this.message);

  @override
  String toString() => message;
}

/// بيانات الجلسة الحالية (في الذاكرة).
class Session {
  static String? token;
  static Map<String, dynamic>? user;

  static bool get isLoggedIn => token != null;
  static String get role => (user?['role'] ?? '').toString();
  static String get name =>
      (user?['fullName'] ?? user?['companyName'] ?? '').toString();

  /// يحفظ الرد القادم من login / register.
  static void save(Map<String, dynamic> body) {
    token = body['token']?.toString();
    final u = body['user'];
    user = u is Map ? Map<String, dynamic>.from(u) : null;
  }

  static void clear() {
    token = null;
    user = null;
  }
}

/// الاتصال بالـ Backend.
///
/// العنوان تلقائي: Android Emulator -> 10.0.2.2 ، باقي المنصات -> localhost.
/// على موبايل حقيقي شغّل التطبيق هكذا:
///   flutter run --dart-define=API_URL=http://192.168.1.10:5000/api
class ApiService {
  static const String _override = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://localhost:5000/api';
  }

  static Future<Map<String, dynamic>> get(String path,
          {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query);

  static Future<Map<String, dynamic>> post(String path, [Object? body]) =>
      _send('POST', path, body: body);

  static Future<Map<String, dynamic>> put(String path, [Object? body]) =>
      _send('PUT', path, body: body);

  static Future<Map<String, dynamic>> patch(String path, [Object? body]) =>
      _send('PATCH', path, body: body);

  static Future<Map<String, dynamic>> delete(String path) =>
      _send('DELETE', path);

  static Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
  }) async {
    var uri = Uri.parse('$baseUrl$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(
        queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
      );
    }

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Session.token != null) 'Authorization': 'Bearer ${Session.token}',
    };
    final payload = body == null ? null : jsonEncode(body);

    http.Response response;
    try {
      final Future<http.Response> request;
      switch (method) {
        case 'POST':
          request = http.post(uri, headers: headers, body: payload);
          break;
        case 'PUT':
          request = http.put(uri, headers: headers, body: payload);
          break;
        case 'PATCH':
          request = http.patch(uri, headers: headers, body: payload);
          break;
        case 'DELETE':
          request = http.delete(uri, headers: headers);
          break;
        default:
          request = http.get(uri, headers: headers);
      }
      response = await request.timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ApiException(0, 'انتهت مهلة الاتصال بالسيرفر، حاول مرة أخرى');
    } catch (_) {
      throw ApiException(0, 'تعذر الاتصال بالسيرفر. تأكد أن الـ Backend يعمل');
    }

    Map<String, dynamic> data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(response.statusCode, 'رد غير متوقع من السيرفر');
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] != false) {
      return data;
    }
    if (response.statusCode == 401 && Session.isLoggedIn) {
      Session.clear();
    }
    throw ApiException(
      response.statusCode,
      data['message']?.toString() ?? 'حدث خطأ غير متوقع',
    );
  }

  /// رسالة جاهزة للعرض من أي استثناء.
  static String messageOf(Object error) =>
      error is ApiException ? error.message : 'حدث خطأ غير متوقع';
}
