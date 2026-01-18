// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AppSettingsImpl _$$AppSettingsImplFromJson(Map<String, dynamic> json) =>
    _$AppSettingsImpl(
      userId: json['user_id'] as String,
      darkMode: json['dark_mode'] as bool? ?? false,
      primaryColor: json['primary_color'] as String?,
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$AppSettingsImplToJson(_$AppSettingsImpl instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'dark_mode': instance.darkMode,
      'primary_color': instance.primaryColor,
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
