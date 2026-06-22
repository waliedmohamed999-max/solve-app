import '../../domain/entities/merchant_order.dart';

class OrderModel extends MerchantOrder {
  const OrderModel({
    required super.id,
    required super.orderNumber,
    required super.customerName,
    required super.status,
    required super.statusLabel,
    required super.paymentStatus,
    required super.total,
    required super.createdAt,
    super.customerPhone,
    super.customerEmail,
    super.city,
    super.address,
    super.source,
    super.paymentStatusKey,
    super.paymentMethod,
    super.shippingMethod,
    super.shippingStatus,
    super.subtotal,
    super.discount,
    super.shippingFee,
    super.tax,
    super.currency,
    super.updatedAtHuman,
    super.items,
    super.timeline,
    super.notes,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final statusKey = _string(json, 'status_key', 'new');

    return OrderModel(
      id: _string(json, 'id'),
      orderNumber: _string(json, 'order_number', _string(json, 'id')),
      customerName: _string(json, 'customer', 'عميل'),
      customerPhone: _nullableString(json, 'phone'),
      customerEmail: _nullableString(json, 'customer_email'),
      city: _nullableString(json, 'city'),
      address: _nullableString(json, 'address'),
      source: _nullableString(json, 'source'),
      status: OrderStatusX.fromApiKey(statusKey),
      statusLabel: _string(json, 'status', 'جديد'),
      paymentStatus: _string(json, 'payment_status', 'غير محدد'),
      paymentStatusKey: _nullableString(json, 'payment_status_key'),
      paymentMethod: _nullableString(json, 'payment_method'),
      shippingMethod: _nullableString(json, 'shipping_method'),
      shippingStatus: _nullableString(json, 'shipping_status'),
      total: _string(json, 'total', '0 ر.س'),
      subtotal: _nullableString(json, 'subtotal'),
      discount: _nullableString(json, 'discount'),
      shippingFee: _nullableString(json, 'shipping_fee'),
      tax: _nullableString(json, 'tax'),
      currency: _nullableString(json, 'currency'),
      createdAt: _string(json, 'created_at', '-'),
      updatedAtHuman: _nullableString(json, 'updated_at_human'),
      items: _listOfMaps(json['items']).map(OrderItemModel.fromJson).toList(),
      timeline: _listOfMaps(json['timeline'])
          .map(OrderTimelineStepModel.fromJson)
          .toList(),
      notes: _listOfMaps(json['notes']).map(OrderNoteModel.fromJson).toList(),
    );
  }

  static String _string(
    Map<String, dynamic> json,
    String key, [
    String fallback = '',
  ]) {
    final value = json[key];
    if (value == null) return fallback;

    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static String? _nullableString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;

    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static List<Map<String, dynamic>> _listOfMaps(Object? value) {
    if (value is! List) return const [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}

class OrderItemModel extends OrderItem {
  const OrderItemModel({
    required super.name,
    required super.quantity,
    required super.price,
    super.productId,
    super.sku,
    super.lineTotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      name: _string(json, 'name', 'منتج'),
      quantity: int.tryParse(_string(json, 'qty', '1')) ?? 1,
      price: _string(json, 'price', '0 ر.س'),
      productId: _nullableString(json, 'product_id'),
      sku: _nullableString(json, 'sku'),
      lineTotal: _nullableString(json, 'line_total'),
    );
  }

  static String _string(
    Map<String, dynamic> json,
    String key, [
    String fallback = '',
  ]) {
    final value = json[key];
    if (value == null) return fallback;

    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static String? _nullableString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;

    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}

class OrderTimelineStepModel extends OrderTimelineStep {
  const OrderTimelineStepModel({
    required super.label,
    required super.time,
    required super.state,
  });

  factory OrderTimelineStepModel.fromJson(Map<String, dynamic> json) {
    return OrderTimelineStepModel(
      label: _string(json, 'label', 'تحديث الطلب'),
      time: _string(json, 'time', '-'),
      state: _string(json, 'state', 'pending'),
    );
  }

  static String _string(
    Map<String, dynamic> json,
    String key, [
    String fallback = '',
  ]) {
    final value = json[key];
    if (value == null) return fallback;

    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }
}

class OrderNoteModel extends OrderNote {
  const OrderNoteModel({
    required super.body,
    required super.actor,
    required super.createdAt,
  });

  factory OrderNoteModel.fromJson(Map<String, dynamic> json) {
    return OrderNoteModel(
      body: _string(json, 'body', 'ملاحظة داخلية'),
      actor: _string(json, 'actor', 'Partner'),
      createdAt: _string(json, 'created_at', '-'),
    );
  }

  static String _string(
    Map<String, dynamic> json,
    String key, [
    String fallback = '',
  ]) {
    final value = json[key];
    if (value == null) return fallback;

    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }
}
