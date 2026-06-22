import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class LoginMerchant {
  const LoginMerchant(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call({
    required String username,
    required String password,
  }) {
    return _repository.login(username: username, password: password);
  }
}
