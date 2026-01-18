// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chudi_measurement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChudiMeasurementImpl _$$ChudiMeasurementImplFromJson(
  Map<String, dynamic> json,
) => _$ChudiMeasurementImpl(
  id: json['id'] as String,
  measurementId: json['measurement_id'] as String,
  topLength: (json['top_length'] as num?)?.toDouble(),
  chest: (json['chest'] as num?)?.toDouble(),
  hip: (json['hip'] as num?)?.toDouble(),
  waist: (json['waist'] as num?)?.toDouble(),
  sleeveLength: (json['sleeve_length'] as num?)?.toDouble(),
  armHole: (json['arm_hole'] as num?)?.toDouble(),
  capHeight: (json['cap_height'] as num?)?.toDouble(),
  frontNeck: (json['front_neck'] as num?)?.toDouble(),
  backNeck: (json['back_neck'] as num?)?.toDouble(),
  shoulder: (json['shoulder'] as num?)?.toDouble(),
  pantLength: (json['pant_length'] as num?)?.toDouble(),
  pantWaist: (json['pant_waist'] as num?)?.toDouble(),
  pantBottomRound: (json['pant_bottom_round'] as num?)?.toDouble(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$ChudiMeasurementImplToJson(
  _$ChudiMeasurementImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'measurement_id': instance.measurementId,
  'top_length': instance.topLength,
  'chest': instance.chest,
  'hip': instance.hip,
  'waist': instance.waist,
  'sleeve_length': instance.sleeveLength,
  'arm_hole': instance.armHole,
  'cap_height': instance.capHeight,
  'front_neck': instance.frontNeck,
  'back_neck': instance.backNeck,
  'shoulder': instance.shoulder,
  'pant_length': instance.pantLength,
  'pant_waist': instance.pantWaist,
  'pant_bottom_round': instance.pantBottomRound,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
