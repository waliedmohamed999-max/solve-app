import '../../domain/entities/auth_session.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.userName,
    required super.username,
    required super.storeName,
    required super.storeId,
    super.role,
    super.defaultOrderId,
    this.accessToken,
    this.refreshToken,
  });

  final String? accessToken;
  final String? refreshToken;

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final user = _asMap(json['user']);
    final store = _asMap(json['store']);

    return AuthSessionModel(
      userName: _string(user, 'name', _string(user, 'username', 'تاجر')),
      username: _string(user, 'username'),
      role: _nullableString(user, 'role'),
      storeName: _string(store, 'name', 'متجر Solve'),
      storeId: _string(store, 'store_id'),
      defaultOrderId: _nullableString(json, 'default_order_id'),
      accessToken: _nullableString(json, 'access_token'),
      refreshToken: _nullableString(json, 'refresh_token'),
    );
  }

  static Map<String, dynamic> _asMap(Object? value) {
    return value is Map
        ? Map<String, dynamic>.from(value)
        : <String, dynamic>{};
  }

  static String _string(
    Map<String, dynamic> json,
    String key, [
    String fallback = '',
  ]) {
    final value = json[key];
    if (value == null) return fallback;

    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static String? _nullableString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;

    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
