import 'package:equatable/equatable.dart';

enum OrderStatus {
  newOrder,
  processing,
  ready,
  delivery,
  completed,
  cancelled,
  returnRequested,
  returned,
}

extension OrderStatusX on OrderStatus {
  String get apiKey {
    return switch (this) {
      OrderStatus.newOrder => 'new',
      OrderStatus.processing => 'processing',
      OrderStatus.ready => 'ready',
      OrderStatus.delivery => 'delivery',
      OrderStatus.completed => 'completed',
      OrderStatus.cancelled => 'cancelled',
      OrderStatus.returnRequested => 'return_requested',
      OrderStatus.returned => 'returned',
    };
  }

  String get arabicLabel {
    return switch (this) {
      OrderStatus.newOrder => 'جديد',
      OrderStatus.processing => 'جاري التجهيز',
      OrderStatus.ready => 'جاهز',
      OrderStatus.delivery => 'جاري التوصيل',
      OrderStatus.completed => 'مكتمل',
      OrderStatus.cancelled => 'ملغي',
      OrderStatus.returnRequested => 'قيد الاسترجاع',
      OrderStatus.returned => 'مسترجع',
    };
  }

  static OrderStatus fromApiKey(String? value) {
    return switch (value) {
      'processing' => OrderStatus.processing,
      'ready' => OrderStatus.ready,
      'delivery' => OrderStatus.delivery,
      'completed' => OrderStatus.completed,
      'cancelled' => OrderStatus.cancelled,
      'return_requested' => OrderStatus.returnRequested,
      'returned' => OrderStatus.returned,
      _ => OrderStatus.newOrder,
    };
  }
}

class MerchantOrder extends Equatable {
  const MerchantOrder({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.status,
    required this.statusLabel,
    required this.paymentStatus,
    required this.total,
    required this.createdAt,
    this.customerPhone,
    this.customerEmail,
    this.city,
    this.address,
    this.source,
    this.paymentStatusKey,
    this.paymentMethod,
    this.shippingMethod,
    this.shippingStatus,
    this.subtotal,
    this.discount,
    this.shippingFee,
    this.tax,
    this.currency,
    this.updatedAtHuman,
    this.items = const [],
    this.timeline = const [],
    this.notes = const [],
  });

  final String id;
  final String orderNumber;
  final String customerName;
  final String? customerPhone;
  final String? customerEmail;
  final String? city;
  final String? address;
  final String? source;
  final OrderStatus status;
  final String statusLabel;
  final String paymentStatus;
  final String? paymentStatusKey;
  final String? paymentMethod;
  final String? shippingMethod;
  final String? shippingStatus;
  final String total;
  final String? subtotal;
  final String? discount;
  final String? shippingFee;
  final String? tax;
  final String? currency;
  final String createdAt;
  final String? updatedAtHuman;
  final List<OrderItem> items;
  final List<OrderTimelineStep> timeline;
  final List<OrderNote> notes;

  MerchantOrder copyWith({
    String? id,
    String? orderNumber,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? city,
    String? address,
    String? source,
    OrderStatus? status,
    String? statusLabel,
    String? paymentStatus,
    String? paymentStatusKey,
    String? paymentMethod,
    String? shippingMethod,
    String? shippingStatus,
    String? total,
    String? subtotal,
    String? discount,
    String? shippingFee,
    String? tax,
    String? currency,
    String? createdAt,
    String? updatedAtHuman,
    List<OrderItem>? items,
    List<OrderTimelineStep>? timeline,
    List<OrderNote>? notes,
  }) {
    return MerchantOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      city: city ?? this.city,
      address: address ?? this.address,
      source: source ?? this.source,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentStatusKey: paymentStatusKey ?? this.paymentStatusKey,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      shippingMethod: shippingMethod ?? this.shippingMethod,
      shippingStatus: shippingStatus ?? this.shippingStatus,
      total: total ?? this.total,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      shippingFee: shippingFee ?? this.shippingFee,
      tax: tax ?? this.tax,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      updatedAtHuman: updatedAtHuman ?? this.updatedAtHuman,
      items: items ?? this.items,
      timeline: timeline ?? this.timeline,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        orderNumber,
        customerName,
        customerPhone,
        customerEmail,
        city,
        address,
        source,
        status,
        statusLabel,
        paymentStatus,
        paymentStatusKey,
        paymentMethod,
        shippingMethod,
        shippingStatus,
        total,
        subtotal,
        discount,
        shippingFee,
        tax,
        currency,
        createdAt,
        updatedAtHuman,
        items,
        timeline,
        notes,
      ];
}

class OrderItem extends Equatable {
  const OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
    this.productId,
    this.sku,
    this.lineTotal,
  });

  final String name;
  final int quantity;
  final String price;
  final String? productId;
  final String? sku;
  final String? lineTotal;

  @override
  List<Object?> get props => [name, quantity, price, productId, sku, lineTotal];
}

class OrderTimelineStep extends Equatable {
  const OrderTimelineStep({
    required this.label,
    required this.time,
    required this.state,
  });

  final String label;
  final String time;
  final String state;

  bool get isDone => state == 'done';

  @override
  List<Object?> get props => [label, time, state];
}

class OrderNote extends Equatable {
  const OrderNote({
    required this.body,
    required this.actor,
    required this.createdAt,
  });

  final String body;
  final String actor;
  final String createdAt;

  @override
  List<Object?> get props => [body, actor, createdAt];
}
