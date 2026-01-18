import 'package:freezed_annotation/freezed_annotation.dart';

part 'order.freezed.dart';
part 'order.g.dart';

enum OrderStatus { inProgress, completed }

extension OrderStatusExtension on OrderStatus {
  String get value {
    switch (this) {
      case OrderStatus.inProgress:
        return 'IN_PROGRESS';
      case OrderStatus.completed:
        return 'COMPLETED';
    }
  }

  static OrderStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'IN_PROGRESS':
        return OrderStatus.inProgress;
      case 'COMPLETED':
        return OrderStatus.completed;
      default:
        return OrderStatus.inProgress;
    }
  }
}

class OrderStatusConverter implements JsonConverter<OrderStatus, String> {
  const OrderStatusConverter();

  @override
  OrderStatus fromJson(String json) {
    return OrderStatusExtension.fromString(json);
  }

  @override
  String toJson(OrderStatus object) {
    return object.value;
  }
}

@freezed
class Order with _$Order {
  const factory Order({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'customer_id') required String customerId,
    @JsonKey(name: 'order_date') DateTime? orderDate,
    @JsonKey(name: 'delivery_date') DateTime? deliveryDate,
    @OrderStatusConverter()
    @Default(OrderStatus.inProgress)
    OrderStatus status,
    String? remarks,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}

