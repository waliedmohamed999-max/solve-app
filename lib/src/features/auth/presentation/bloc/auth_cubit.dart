import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/usecases/login_merchant.dart';
import '../../domain/usecases/logout_merchant.dart';
import '../../domain/usecases/restore_session.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required LoginMerchant loginMerchant,
    required LogoutMerchant logoutMerchant,
    required RestoreSession restoreSession,
  })  : _loginMerchant = loginMerchant,
        _logoutMerchant = logoutMerchant,
        _restoreSession = restoreSession,
        super(const AuthState());

  final LoginMerchant _loginMerchant;
  final LogoutMerchant _logoutMerchant;
  final RestoreSession _restoreSession;

  Future<void> restore() async {
    emit(state.copyWith(status: AuthStatus.checking, clearError: true));

    try {
      final session =
          await _restoreSession().timeout(const Duration(seconds: 4));
      emit(
        session == null
            ? const AuthState(status: AuthStatus.unauthenticated)
            : AuthState(status: AuthStatus.authenticated, session: session),
      );
    } catch (_) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    try {
      final session = await _loginMerchant(
        username: username,
        password: password,
      );
      emit(AuthState(status: AuthStatus.authenticated, session: session));
    } catch (error) {
      emit(
        AuthState(
          status: AuthStatus.failure,
          errorMessage: _friendlyMessage(error),
        ),
      );
    }
  }

  Future<void> registerMerchant({
    required String ownerName,
    required String storeName,
    required String username,
    required String packageName,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    await Future<void>.delayed(const Duration(milliseconds: 450));

    final session = AuthSession(
      userName: ownerName,
      username: username,
      storeName: storeName,
      storeId: _storeIdFrom(storeName),
      role: 'merchant:$packageName',
    );

    emit(AuthState(status: AuthStatus.authenticated, session: session));
  }

  Future<void> requestPasswordReset({required String username}) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    await Future<void>.delayed(const Duration(milliseconds: 450));

    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> logout() async {
    await _logoutMerchant();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  String _friendlyMessage(Object error) {
    if (error is ApiException) return error.message;
    return 'حدث خطأ غير متوقع أثناء تسجيل الدخول.';
  }

  String _storeIdFrom(String storeName) {
    final normalized = storeName.trim().toLowerCase();
    if (normalized.isEmpty) return 'merchant-store';
    return normalized
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'[^a-z0-9\-\u0600-\u06FF]'), '');
  }
}
