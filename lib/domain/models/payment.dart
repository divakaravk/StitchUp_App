import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment.freezed.dart';
part 'payment.g.dart';

enum PaymentMode { cash, upi }

extension PaymentModeExtension on PaymentMode {
  String get value {
    switch (this) {
      case PaymentMode.cash:
        return 'CASH';
      case PaymentMode.upi:
        return 'UPI';
    }
  }

  static PaymentMode fromString(String value) {
    switch (value.toUpperCase()) {
      case 'CASH':
        return PaymentMode.cash;
      case 'UPI':
        return PaymentMode.upi;
      default:
        return PaymentMode.cash;
    }
  }
}

class PaymentModeConverter implements JsonConverter<PaymentMode, String> {
  const PaymentModeConverter();

  @override
  PaymentMode fromJson(String json) {
    return PaymentModeExtension.fromString(json);
  }

  @override
  String toJson(PaymentMode object) {
    return object.value;
  }
}

@freezed
class Payment with _$Payment {
  const factory Payment({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'order_id') String? orderId,
    @JsonKey(name: 'customer_id') required String customerId,
    required double amount,
    @PaymentModeConverter()
    @JsonKey(name: 'payment_mode')
    required PaymentMode paymentMode,
    @JsonKey(name: 'payment_date') DateTime? paymentDate,
    @JsonKey(name: 'is_received') @Default(false) bool isReceived,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Payment;

  factory Payment.fromJson(Map<String, dynamic> json) =>
      _$PaymentFromJson(json);
}

