import 'package:equatable/equatable.dart';

import '../../domain/entities/merchant_order.dart';

enum OrderDetailsStatus {
  initial,
  loading,
  loaded,
  updatingStatus,
  failure,
}

class OrderDetailsState extends Equatable {
  const OrderDetailsState({
    this.status = OrderDetailsStatus.initial,
    this.order,
    this.errorMessage,
    this.successMessage,
  });

  final OrderDetailsStatus status;
  final MerchantOrder? order;
  final String? errorMessage;
  final String? successMessage;

  bool get isLoading => status == OrderDetailsStatus.loading;

  bool get isUpdating => status == OrderDetailsStatus.updatingStatus;

  OrderDetailsState copyWith({
    OrderDetailsStatus? status,
    MerchantOrder? order,
    String? errorMessage,
    String? successMessage,
    bool clearMessages = false,
  }) {
    return OrderDetailsState(
      status: status ?? this.status,
      order: order ?? this.order,
      errorMessage: clearMessages ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearMessages ? null : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [status, order, errorMessage, successMessage];
}
