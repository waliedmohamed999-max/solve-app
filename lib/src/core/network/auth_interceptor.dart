import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../storage/secure_token_storage.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required Dio dio,
    required SecureTokenStorage tokenStorage,
  })  : _dio = dio,
        _tokenStorage = tokenStorage;

  final Dio _dio;
  final SecureTokenStorage _tokenStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final accessToken = await _tokenStorage.readAccessToken();

    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_shouldRefresh(err)) {
      handler.next(err);
      return;
    }

    try {
      final refreshToken = await _tokenStorage.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        handler.next(err);
        return;
      }

      // TODO: اربط هذا المسار مع مسار JWT refresh الحقيقي في الباك إند.
      final refreshDio = Dio(_dio.options);
      final response = await refreshDio.post<dynamic>(
        ApiConfig.refreshTokenPath,
        data: {'refresh_token': refreshToken},
      );

      final payload = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{};
      final accessToken = payload['access_token']?.toString();
      final nextRefreshToken =
          payload['refresh_token']?.toString() ?? refreshToken;

      if (accessToken == null || accessToken.isEmpty) {
        handler.next(err);
        return;
      }

      await _tokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: nextRefreshToken,
      );

      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $accessToken';

      final retryResponse = await _dio.fetch<dynamic>(retryOptions);
      handler.resolve(retryResponse);
    } catch (_) {
      await _tokenStorage.clear();
      handler.next(err);
    }
  }

  bool _shouldRefresh(DioException error) {
    final isUnauthorized = error.response?.statusCode == 401;
    final isRefreshRequest =
        error.requestOptions.path == ApiConfig.refreshTokenPath;

    return isUnauthorized && !isRefreshRequest;
  }
}
