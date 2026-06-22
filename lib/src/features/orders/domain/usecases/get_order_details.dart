import '../entities/merchant_order.dart';
import '../repositories/orders_repository.dart';

class GetOrderDetails {
  const GetOrderDetails(this._repository);

  final OrdersRepository _repository;

  Future<MerchantOrder> call(String orderId) {
    return _repository.getOrderDetails(orderId);
  }
}
