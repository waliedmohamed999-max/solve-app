import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/merchant_order.dart';
import '../../domain/usecases/get_order_details.dart';
import '../../domain/usecases/update_order_status.dart';
import 'order_details_state.dart';

class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  OrderDetailsCubit({
    required GetOrderDetails getOrderDetails,
    required UpdateOrderStatus updateOrderStatus,
  })  : _getOrderDetails = getOrderDetails,
        _updateOrderStatus = updateOrderStatus,
        super(const OrderDetailsState());

  final GetOrderDetails _getOrderDetails;
  final UpdateOrderStatus _updateOrderStatus;

  Future<void> loadOrder(String orderId) async {
    emit(state.copyWith(
        status: OrderDetailsStatus.loading, clearMessages: true));

    try {
      final order = await _getOrderDetails(orderId);
      emit(
        state.copyWith(
          status: OrderDetailsStatus.loaded,
          order: order,
          clearMessages: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: OrderDetailsStatus.failure,
          errorMessage: _friendlyMessage(error),
        ),
      );
    }
  }

  Future<void> changeStatus(OrderStatus nextStatus) async {
    final currentOrder = state.order;
    if (currentOrder == null || state.isUpdating) return;

    emit(
      state.copyWith(
        status: OrderDetailsStatus.updatingStatus,
        clearMessages: true,
      ),
    );

    try {
      final updatedOrder = await _updateOrderStatus(
        orderId: currentOrder.id,
        status: nextStatus,
      );

      emit(
        state.copyWith(
          status: OrderDetailsStatus.loaded,
          order: updatedOrder,
          successMessage: 'تم تحديث حالة الطلب إلى ${nextStatus.arabicLabel}',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: OrderDetailsStatus.loaded,
          order: currentOrder,
          errorMessage: _friendlyMessage(error),
        ),
      );
    }
  }

  String _friendlyMessage(Object error) {
    if (error is ApiException) return error.message;
    return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
  }
}
