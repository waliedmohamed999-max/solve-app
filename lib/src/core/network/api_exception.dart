import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      final message = data['message'] ?? data['error'];
      if (message is String && message.trim().isNotEmpty) {
        return ApiException(message, statusCode: response?.statusCode);
      }
    }

    return ApiException(
      switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout =>
          'انتهت مهلة الاتصال. تأكد من الإنترنت وحاول مرة أخرى.',
        DioExceptionType.badResponse =>
          'تعذر تنفيذ الطلب. رمز الخطأ: ${response?.statusCode ?? '-'}',
        DioExceptionType.connectionError =>
          'تعذر الاتصال بالخادم. تحقق من رابط الـ API.',
        _ => 'حدث خطأ غير متوقع. حاول مرة أخرى.',
      },
      statusCode: response?.statusCode,
    );
  }

  @override
  String toString() => message;
}
