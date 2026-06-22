import '../entities/merchant_order.dart';
import '../repositories/orders_repository.dart';

class UpdateOrderStatus {
  const UpdateOrderStatus(this._repository);

  final OrdersRepository _repository;

  Future<MerchantOrder> call({
    required String orderId,
    required OrderStatus status,
  }) {
    return _repository.updateOrderStatus(orderId: orderId, status: status);
  }
}
