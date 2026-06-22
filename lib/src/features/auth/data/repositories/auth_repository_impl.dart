import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureTokenStorage tokenStorage,
  })  : _remoteDataSource = remoteDataSource,
        _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final SecureTokenStorage _tokenStorage;

  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    try {
      final session = await _remoteDataSource.login(
        username: username,
        password: password,
      );

      final accessToken = session.accessToken;
      final refreshToken = session.refreshToken;

      if (accessToken == null || refreshToken == null) {
        throw const ApiException('لم يرجع الخادم بيانات جلسة صالحة.');
      }

      await _tokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );

      return session;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException('صيغة بيانات تسجيل الدخول غير صحيحة.');
    }
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final token = await _tokenStorage.readAccessToken();
    if (token == null || token.isEmpty) return null;

    try {
      return await _remoteDataSource.me();
    } on DioException catch (_) {
      await _tokenStorage.clear();
      return null;
    } on FormatException {
      await _tokenStorage.clear();
      return null;
    }
  }

  @override
  Future<void> logout() => _tokenStorage.clear();
}
