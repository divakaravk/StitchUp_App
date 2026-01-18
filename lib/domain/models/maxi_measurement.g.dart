// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'maxi_measurement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MaxiMeasurementImpl _$$MaxiMeasurementImplFromJson(
  Map<String, dynamic> json,
) => _$MaxiMeasurementImpl(
  id: json['id'] as String,
  measurementId: json['measurement_id'] as String,
  fullHeight: (json['full_height'] as num?)?.toDouble(),
  topLength: (json['top_length'] as num?)?.toDouble(),
  chest: (json['chest'] as num?)?.toDouble(),
  hip: (json['hip'] as num?)?.toDouble(),
  waist: (json['waist'] as num?)?.toDouble(),
  sleeveLength: (json['sleeve_length'] as num?)?.toDouble(),
  armHole: (json['arm_hole'] as num?)?.toDouble(),
  bottomRound: (json['bottom_round'] as num?)?.toDouble(),
  capHeight: (json['cap_height'] as num?)?.toDouble(),
  frontNeck: (json['front_neck'] as num?)?.toDouble(),
  backNeck: (json['back_neck'] as num?)?.toDouble(),
  neckWidth: (json['neck_width'] as num?)?.toDouble(),
  shoulder: (json['shoulder'] as num?)?.toDouble(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$MaxiMeasurementImplToJson(
  _$MaxiMeasurementImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'measurement_id': instance.measurementId,
  'full_height': instance.fullHeight,
  'top_length': instance.topLength,
  'chest': instance.chest,
  'hip': instance.hip,
  'waist': instance.waist,
  'sleeve_length': instance.sleeveLength,
  'arm_hole': instance.armHole,
  'bottom_round': instance.bottomRound,
  'cap_height': instance.capHeight,
  'front_neck': instance.frontNeck,
  'back_neck': instance.backNeck,
  'neck_width': instance.neckWidth,
  'shoulder': instance.shoulder,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
