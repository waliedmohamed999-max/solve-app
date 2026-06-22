import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solve_merchant_app/src/features/auth/domain/entities/auth_session.dart';
import 'package:solve_merchant_app/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:solve_merchant_app/src/features/auth/domain/usecases/login_merchant.dart';
import 'package:solve_merchant_app/src/features/auth/domain/usecases/logout_merchant.dart';
import 'package:solve_merchant_app/src/features/auth/domain/usecases/restore_session.dart';
import 'package:solve_merchant_app/src/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:solve_merchant_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:solve_merchant_app/src/features/auth/presentation/pages/login_page.dart';

void main() {
  testWidgets('login page renders cleanly on phone size', (tester) async {
    tester.view.physicalSize = const Size(401, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpLoginPage(tester);

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('دخول'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('register flow creates a merchant session for the dashboard',
      (tester) async {
    tester.view.physicalSize = const Size(401, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = await _pumpLoginPage(tester);

    await tester.tap(find.text('ليس لديك حساب؟ إنشاء حساب جديد'));
    await tester.pumpAndSettle();

    expect(find.text('بيانات التسجيل'), findsOneWidget);
    expect(find.text('اسم المسؤول'), findsOneWidget);

    await tester.ensureVisible(find.text('التالي: اختيار الباقة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي: اختيار الباقة'));
    await tester.pumpAndSettle();

    expect(find.text('اختيار الباقة'), findsOneWidget);
    expect(find.text('تفعيل باقة Growth'), findsOneWidget);
    expect(find.text('طلبات غير محدودة'), findsOneWidget);

    await tester.tap(find.text('تفعيل باقة Growth'));
    await tester.pumpAndSettle();

    expect(find.text('مرحباً مالك المتجر'), findsOneWidget);
    expect(find.text('الدخول إلى الداشبورد'), findsOneWidget);

    await tester.tap(find.text('الدخول إلى الداشبورد'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(cubit.state.status, AuthStatus.authenticated);
    expect(cubit.state.session?.storeName, 'متجر أطلس');
    expect(cubit.state.session?.role, 'merchant:Growth');
    expect(tester.takeException(), isNull);
  });

  testWidgets('password reset flow returns to login with confirmation',
      (tester) async {
    tester.view.physicalSize = const Size(401, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpLoginPage(tester);

    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();

    expect(find.text('استعادة كلمة المرور'), findsOneWidget);

    await tester.tap(find.text('إرسال رابط الاستعادة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('أرسلنا تعليمات استعادة كلمة المرور إلى بريدك.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<AuthCubit> _pumpLoginPage(WidgetTester tester) async {
  final repository = _FakeAuthRepository();
  final cubit = AuthCubit(
    loginMerchant: LoginMerchant(repository),
    logoutMerchant: LogoutMerchant(repository),
    restoreSession: RestoreSession(repository),
  );

  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ar'),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: BlocProvider.value(
          value: cubit,
          child: const LoginPage(),
        ),
      ),
    ),
  );

  await tester.pumpAndSettle();
  return cubit;
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthSession> login(
      {required String username, required String password}) async {
    return AuthSession(
      userName: 'Merchant',
      username: username,
      storeName: 'متجر أطلس',
      storeId: 'atlas',
    );
  }

  @override
  Future<void> logout() async {}

  @override
  Future<AuthSession?> restoreSession() async => null;
}
