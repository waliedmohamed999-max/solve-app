class ApiConfig {
  const ApiConfig._();

  /// ضع هنا رابط API لوحة الشريك عند التشغيل:
  /// flutter run --dart-define=API_BASE_URL=https://your-domain.com/api/partner
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/partner',
  );

  /// غيّر هذا المسار إذا كان مسار تجديد JWT في الباك إند مختلفاً.
  /// مثال شائع: /auth/refresh أو /merchant/auth/refresh
  static const refreshTokenPath = String.fromEnvironment(
    'REFRESH_TOKEN_PATH',
    defaultValue: '/auth/refresh',
  );

  /// الباك إند الحالي كان يدعم PATCH، وأضيف له PUT للتطبيق.
  /// لو أردت استخدام PATCH شغّل:
  /// --dart-define=USE_PUT_ORDER_STATUS=false
  static const usePutForOrderStatus = bool.fromEnvironment(
    'USE_PUT_ORDER_STATUS',
    defaultValue: true,
  );
}
