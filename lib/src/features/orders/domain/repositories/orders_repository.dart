import '../entities/merchant_order.dart';

abstract class OrdersRepository {
  Future<MerchantOrder> getOrderDetails(String orderId);

  Future<MerchantOrder> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
  });
}
