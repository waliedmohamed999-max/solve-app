import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../storage/secure_token_storage.dart';
import 'auth_interceptor.dart';

class ApiClient {
  const ApiClient._();

  static Dio create({required SecureTokenStorage tokenStorage}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(dio: dio, tokenStorage: tokenStorage),
      LogInterceptor(requestBody: true, responseBody: false),
    ]);

    return dio;
  }
}
