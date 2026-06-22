import 'package:dio/dio.dart';

import '../models/auth_session_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String username,
    required String password,
  });

  Future<AuthSessionModel> me();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthSessionModel> login({
    required String username,
    required String password,
  }) async {
    // ضع رابط API في ApiConfig.baseUrl.
    // POST /api/partner/auth/login
    final response = await _dio.post<dynamic>(
      '/auth/login',
      data: {
        'username': username,
        'password': password,
      },
    );

    return AuthSessionModel.fromJson(_asMap(response.data));
  }

  @override
  Future<AuthSessionModel> me() async {
    final response = await _dio.get<dynamic>('/auth/me');
    return AuthSessionModel.fromJson(_asMap(response.data));
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw const FormatException('Invalid auth response payload.');
  }
}
