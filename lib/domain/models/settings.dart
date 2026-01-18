import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings.freezed.dart';
part 'settings.g.dart';

@freezed
class AppSettings with _$AppSettings {
  const factory AppSettings({
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'dark_mode') @Default(false) bool darkMode,
    @JsonKey(name: 'primary_color') String? primaryColor,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);
}

