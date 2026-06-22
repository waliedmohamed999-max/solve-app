import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/merchant_order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_data_source.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._remoteDataSource);

  final OrdersRemoteDataSource _remoteDataSource;

  @override
  Future<MerchantOrder> getOrderDetails(String orderId) async {
    try {
      return await _remoteDataSource.fetchOrder(orderId);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException('صيغة بيانات الطلب غير صحيحة من الخادم.');
    }
  }

  @override
  Future<MerchantOrder> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    try {
      return await _remoteDataSource.updateOrderStatus(
        orderId: orderId,
        status: status,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException('صيغة بيانات تحديث الطلب غير صحيحة من الخادم.');
    }
  }
}
