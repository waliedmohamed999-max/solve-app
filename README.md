# Solve Merchant App

تطبيق Flutter للتاجر مبني بهيكل Feature-first Clean Architecture، ومجهز للربط مع API لوحة الشريك الموجودة في Laravel.

## Folder Structure

```text
lib/
  main.dart
  src/
    app/
      app.dart
      di/injection.dart
    core/
      config/api_config.dart
      network/api_client.dart
      network/api_exception.dart
      network/auth_interceptor.dart
      storage/secure_token_storage.dart
      theme/app_theme.dart
    features/
      auth/
        data/
        domain/
        presentation/
      merchant/
        presentation/pages/merchant_shell_page.dart
      orders/
        data/
          datasources/orders_remote_data_source.dart
          models/order_model.dart
          repositories/orders_repository_impl.dart
        domain/
          entities/merchant_order.dart
          repositories/orders_repository.dart
          usecases/get_order_details.dart
          usecases/update_order_status.dart
        presentation/
          bloc/order_details_cubit.dart
          bloc/order_details_state.dart
          pages/order_details_page.dart
```

## الربط مع الباك إند الحالي

المسارات المستخدمة حالياً:

- `POST /api/partner/auth/login`
- `POST /api/partner/auth/refresh`
- `GET /api/partner/auth/me`
- `GET /api/partner/orders/{order}`
- `PUT /api/partner/orders/{order}/status`
- تم ترك دعم `PATCH` من خلال قيمة `USE_PUT_ORDER_STATUS=false` لو احتجت الرجوع للمسار القديم.

تسجيل الدخول في التطبيق مربوط بنفس بيانات لوحة الشريك في Laravel من خلال `PartnerTenantStore::authenticate`، يعني نفس اليوزر والباسورد يفتحوا:

- لوحة الشريك على الويب: `/partner/login`
- تطبيق Flutter: `/api/partner/auth/login`

## حسابات الدخول الجاهزة للداشبورد

| المتجر | اليوزر | الباسورد |
|---|---|---|
| متجر أطلس | `merchant@atlas.sa` | `AtlasMerchant@2026` |
| فريق أطلس | `staff@atlas.sa` | `AtlasStaff@2026` |
| Rowaa Beauty | `merchant@rowaa.sa` | `RowaaMerchant@2026` |
| خدمة عملاء Rowaa | `staff@rowaa.sa` | `RowaaStaff@2026` |

ضع رابط الـ API الخاص بك عند التشغيل:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/partner
```

ولو تريد اختبار طلب معيّن:

```bash
flutter run --dart-define=ORDER_ID=manual-demo-order
```

> ملاحظة: طبقة Dio مجهزة لـ Bearer Token و refresh token، والباك إند الحالي يصدر توكنات API من نفس حسابات الداشبورد.
