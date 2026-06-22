import 'package:equatable/equatable.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.userName,
    required this.username,
    required this.storeName,
    required this.storeId,
    this.role,
    this.defaultOrderId,
  });

  final String userName;
  final String username;
  final String storeName;
  final String storeId;
  final String? role;
  final String? defaultOrderId;

  @override
  List<Object?> get props => [
        userName,
        username,
        storeName,
        storeId,
        role,
        defaultOrderId,
      ];
}
