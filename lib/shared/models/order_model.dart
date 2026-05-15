import 'cart_item.dart';

enum OrderStatus {
  orderPlaced,
  accepted,
  preparing,
  outForDelivery,
  delivered,
}

OrderStatus orderStatusFromString(String value) {
  switch (value) {
    case 'accepted':
      return OrderStatus.accepted;
    case 'preparing':
      return OrderStatus.preparing;
    case 'outForDelivery':
      return OrderStatus.outForDelivery;
    case 'delivered':
      return OrderStatus.delivered;
    default:
      return OrderStatus.orderPlaced;
  }
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.vendorId,
    required this.items,
    required this.subtotal,
    required this.savings,
    required this.deliveryFee,
    required this.status,
    required this.placedAt,
    required this.etaMinutes,
    required this.addressLabel,
    required this.paymentLabel,
  });

  final String id;
  final String vendorId;
  final List<CartItem> items;
  final double subtotal;
  final double savings;
  final double deliveryFee;
  final OrderStatus status;
  final DateTime placedAt;
  final int etaMinutes;
  final String addressLabel;
  final String paymentLabel;

  double get total => subtotal - savings + deliveryFee;

  OrderModel copyWith({
    String? id,
    String? vendorId,
    List<CartItem>? items,
    double? subtotal,
    double? savings,
    double? deliveryFee,
    OrderStatus? status,
    DateTime? placedAt,
    int? etaMinutes,
    String? addressLabel,
    String? paymentLabel,
  }) {
    return OrderModel(
      id: id ?? this.id,
      vendorId: vendorId ?? this.vendorId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      savings: savings ?? this.savings,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      status: status ?? this.status,
      placedAt: placedAt ?? this.placedAt,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      addressLabel: addressLabel ?? this.addressLabel,
      paymentLabel: paymentLabel ?? this.paymentLabel,
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      vendorId: json['vendorId'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      subtotal: (json['subtotal'] as num).toDouble(),
      savings: (json['savings'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      status: orderStatusFromString(json['status'] as String),
      placedAt: DateTime.parse(json['placedAt'] as String),
      etaMinutes: json['etaMinutes'] as int,
      addressLabel: json['addressLabel'] as String,
      paymentLabel: json['paymentLabel'] as String,
    );
  }
}
