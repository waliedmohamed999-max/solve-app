import '../repositories/auth_repository.dart';

class LogoutMerchant {
  const LogoutMerchant(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}
