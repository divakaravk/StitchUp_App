import 'package:freezed_annotation/freezed_annotation.dart';

part 'blouse_measurement.freezed.dart';
part 'blouse_measurement.g.dart';

@freezed
class BlouseMeasurement with _$BlouseMeasurement {
  const factory BlouseMeasurement({
    required String id,
    @JsonKey(name: 'measurement_id') required String measurementId,
    double? height,
    double? chest,
    double? hip,
    @JsonKey(name: 'sleeve_length') double? sleeveLength,
    @JsonKey(name: 'arm_hole') double? armHole,
    @JsonKey(name: 'bottom_round') double? bottomRound,
    @JsonKey(name: 'cap_height') double? capHeight,
    @JsonKey(name: 'neck_front') double? neckFront,
    @JsonKey(name: 'neck_back') double? neckBack,
    @JsonKey(name: 'neck_width') double? neckWidth,
    double? shoulder,
    @JsonKey(name: 'front_length') double? frontLength,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _BlouseMeasurement;

  factory BlouseMeasurement.fromJson(Map<String, dynamic> json) =>
      _$BlouseMeasurementFromJson(json);
}

