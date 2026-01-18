// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PaymentImpl _$$PaymentImplFromJson(Map<String, dynamic> json) =>
    _$PaymentImpl(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      orderId: json['order_id'] as String?,
      customerId: json['customer_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentMode: const PaymentModeConverter().fromJson(
        json['payment_mode'] as String,
      ),
      paymentDate: json['payment_date'] == null
          ? null
          : DateTime.parse(json['payment_date'] as String),
      isReceived: json['is_received'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$PaymentImplToJson(_$PaymentImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'order_id': instance.orderId,
      'customer_id': instance.customerId,
      'amount': instance.amount,
      'payment_mode': const PaymentModeConverter().toJson(instance.paymentMode),
      'payment_date': instance.paymentDate?.toIso8601String(),
      'is_received': instance.isReceived,
      'created_at': instance.createdAt?.toIso8601String(),
    };
