// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blouse_measurement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BlouseMeasurementImpl _$$BlouseMeasurementImplFromJson(
  Map<String, dynamic> json,
) => _$BlouseMeasurementImpl(
  id: json['id'] as String,
  measurementId: json['measurement_id'] as String,
  height: (json['height'] as num?)?.toDouble(),
  chest: (json['chest'] as num?)?.toDouble(),
  hip: (json['hip'] as num?)?.toDouble(),
  sleeveLength: (json['sleeve_length'] as num?)?.toDouble(),
  armHole: (json['arm_hole'] as num?)?.toDouble(),
  bottomRound: (json['bottom_round'] as num?)?.toDouble(),
  capHeight: (json['cap_height'] as num?)?.toDouble(),
  neckFront: (json['neck_front'] as num?)?.toDouble(),
  neckBack: (json['neck_back'] as num?)?.toDouble(),
  neckWidth: (json['neck_width'] as num?)?.toDouble(),
  shoulder: (json['shoulder'] as num?)?.toDouble(),
  frontLength: (json['front_length'] as num?)?.toDouble(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$BlouseMeasurementImplToJson(
  _$BlouseMeasurementImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'measurement_id': instance.measurementId,
  'height': instance.height,
  'chest': instance.chest,
  'hip': instance.hip,
  'sleeve_length': instance.sleeveLength,
  'arm_hole': instance.armHole,
  'bottom_round': instance.bottomRound,
  'cap_height': instance.capHeight,
  'neck_front': instance.neckFront,
  'neck_back': instance.neckBack,
  'neck_width': instance.neckWidth,
  'shoulder': instance.shoulder,
  'front_length': instance.frontLength,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
