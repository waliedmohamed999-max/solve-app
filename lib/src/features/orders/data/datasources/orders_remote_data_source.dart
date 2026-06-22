import 'package:dio/dio.dart';

import '../../../../core/config/api_config.dart';
import '../../domain/entities/merchant_order.dart';
import '../models/order_model.dart';

abstract class OrdersRemoteDataSource {
  Future<OrderModel> fetchOrder(String orderId);

  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
  });
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  const OrdersRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<OrderModel> fetchOrder(String orderId) async {
    // Laravel الحالي: GET /api/partner/orders/{order}
    final response = await _dio.get<dynamic>('/orders/$orderId');
    return OrderModel.fromJson(_asMap(response.data));
  }

  @override
  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    // ضع رابط الـ API الحقيقي في ApiConfig.baseUrl.
    // المسار الحالي بعد التعديل:
    // PUT /api/partner/orders/{order}/status
    // Body: {"status": "processing"}
    final data = {'status': status.apiKey};
    final response = ApiConfig.usePutForOrderStatus
        ? await _dio.put<dynamic>('/orders/$orderId/status', data: data)
        : await _dio.patch<dynamic>('/orders/$orderId/status', data: data);

    return OrderModel.fromJson(_asMap(response.data));
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw const FormatException('Invalid order response payload.');
  }
}
