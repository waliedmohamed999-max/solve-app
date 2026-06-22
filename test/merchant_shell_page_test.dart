import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solve_merchant_app/src/features/auth/domain/entities/auth_session.dart';
import 'package:solve_merchant_app/src/features/merchant/presentation/pages/merchant_shell_page.dart';

void main() {
  testWidgets('merchant shell renders dashboard content on phone size',
      (tester) async {
    await _pumpMerchantShell(tester, const Size(421, 860));

    expect(find.text('مركز قيادة متجرك'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('orders tab renders cleanly on phone size', (tester) async {
    await _pumpMerchantShell(tester, const Size(411, 860));

    await tester.tap(find.text('الطلبات'));
    await tester.pumpAndSettle();

    expect(find.text('مركز الطلبات'), findsOneWidget);
    expect(find.text('أولوية التشغيل الآن'), findsOneWidget);
    expect(find.text('قائمة الطلبات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('products tab renders cleanly on phone size', (tester) async {
    await _pumpMerchantShell(tester, const Size(411, 860));

    await tester.tap(find.text('المنتجات'));
    await tester.pumpAndSettle();

    expect(find.text('مركز المنتجات'), findsOneWidget);
    expect(find.text('أداء كتالوج اليوم'), findsOneWidget);
    expect(find.text('المنتجات النشطة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('product details use newly added dashboard product data',
      (tester) async {
    await _pumpMerchantShell(tester, const Size(411, 900));

    await tester.tap(find.text('المنتجات'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد منتجات بعد'), findsOneWidget);

    await _addProduct(tester, name: 'عطر روز', sku: 'SKU-PR-777');

    final productName = find.text('عطر روز').last;
    await tester.ensureVisible(productName);
    await tester.tap(productName);
    await tester.pumpAndSettle();

    expect(find.text('تفاصيل المنتج'), findsOneWidget);
    expect(find.text('عطر روز'), findsWidgets);
    expect(find.text('SKU-PR-777'), findsWidgets);
    expect(find.text('88 SAR'), findsWidgets);
    expect(find.text('12 قطعة'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets('merchant can add and edit products from the products tab',
      (tester) async {
    await _pumpMerchantShell(tester, const Size(411, 900));

    await tester.tap(find.text('المنتجات'));
    await tester.pumpAndSettle();

    await _addProduct(tester, name: 'عطر روز', sku: 'SKU-PR-777');

    expect(find.text('عطر روز'), findsOneWidget);
    expect(find.text('88 SAR'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'المخزون'), '4');
    await tester.ensureVisible(find.text('حفظ التعديل'));
    await tester.tap(find.text('حفظ التعديل'));
    await tester.pumpAndSettle();

    expect(find.text('4 قطعة'), findsWidgets);
    expect(find.text('منخفض'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets('tools tab renders cleanly on phone size', (tester) async {
    await _pumpMerchantShell(tester, const Size(411, 860));

    await tester.tap(find.text('الأدوات'));
    await tester.pumpAndSettle();

    expect(find.text('مركز الأدوات'), findsOneWidget);
    expect(find.text('لوحة تشغيل الأدوات'), findsOneWidget);
    expect(find.text('أتمتة جاهزة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _addProduct(
  WidgetTester tester, {
  required String name,
  required String sku,
}) async {
  await tester.tap(find.text('إضافة منتج').first);
  await tester.pumpAndSettle();

  await tester.enterText(
      find.widgetWithText(TextFormField, 'اسم المنتج'), name);
  await tester.enterText(find.widgetWithText(TextFormField, 'SKU'), sku);
  await tester.enterText(find.widgetWithText(TextFormField, 'السعر SAR'), '88');
  await tester.enterText(find.widgetWithText(TextFormField, 'المخزون'), '12');
  await tester.enterText(
      find.widgetWithText(TextFormField, 'التصنيف'), 'عناية وجمال');
  await tester.enterText(
      find.widgetWithText(TextFormField, 'المورد'), 'Rowaa Beauty');
  await tester.enterText(
    find.widgetWithText(TextFormField, 'وصف المنتج'),
    'عطر ورد خفيف للطلبات اليومية',
  );

  await tester.ensureVisible(find.text('إضافة المنتج'));
  await tester.tap(find.text('إضافة المنتج'));
  await tester.pumpAndSettle();
}

Future<void> _pumpMerchantShell(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    const MaterialApp(
      locale: Locale('ar'),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MerchantShellPage(
          session: AuthSession(
            userName: 'Merchant',
            username: 'merchant@atlas.sa',
            storeName: 'متجر أطلس',
            storeId: 'atlas',
            defaultOrderId: 'manual-demo-order',
          ),
        ),
      ),
    ),
  );

  await tester.pumpAndSettle();
}
