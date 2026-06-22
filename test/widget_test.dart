import 'package:flutter_test/flutter_test.dart';
import 'package:solve_merchant_app/src/features/orders/domain/entities/merchant_order.dart';

void main() {
  group('OrderStatus', () {
    test('maps api keys into localized labels', () {
      expect(OrderStatusX.fromApiKey('processing'), OrderStatus.processing);
      expect(OrderStatus.processing.apiKey, 'processing');
      expect(OrderStatus.processing.arabicLabel, 'جاري التجهيز');
    });
  });
}
