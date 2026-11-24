import 'dart:convert';

class ApiException implements Exception {
  ApiException(this.status, this.message, [this.fieldErrors = const {}]);

  final int status;
  final String message;
  final Map<String, String> fieldErrors;

  bool get isUnauthorized => status == 401;
  bool get isForbidden => status == 403;
  bool get isNotFound => status == 404;
  bool get isConflict => status == 409;

  factory ApiException.fromResponse(int status, String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final raw = (json['errors'] as Map?) ?? const {};
      final fieldMap = <String, String>{};
      raw.forEach((k, v) {
        fieldMap[k.toString()] = v.toString();
      });
      final detail = json['detail'] as String?;
      if (status >= 500 || status == 405 || status == 415) {
        return ApiException(status, 'Serverda xatolik yuz berdi ($status)');
      }
      return ApiException(
        status,
        detail ?? 'Xatolik yuz berdi ($status)',
        fieldMap,
      );
    } catch (_) {
      return ApiException(status, 'Xatolik yuz berdi ($status)');
    }
  }

  @override
  String toString() => message;
}
