import 'package:freezed_annotation/freezed_annotation.dart';

part 'chudi_measurement.freezed.dart';
part 'chudi_measurement.g.dart';

@freezed
class ChudiMeasurement with _$ChudiMeasurement {
  const factory ChudiMeasurement({
    required String id,
    @JsonKey(name: 'measurement_id') required String measurementId,
    // Top measurements
    @JsonKey(name: 'top_length') double? topLength,
    double? chest,
    double? hip,
    double? waist,
    @JsonKey(name: 'sleeve_length') double? sleeveLength,
    @JsonKey(name: 'arm_hole') double? armHole,
    @JsonKey(name: 'cap_height') double? capHeight,
    @JsonKey(name: 'front_neck') double? frontNeck,
    @JsonKey(name: 'back_neck') double? backNeck,
    double? shoulder,
    // Pant measurements
    @JsonKey(name: 'pant_length') double? pantLength,
    @JsonKey(name: 'pant_waist') double? pantWaist,
    @JsonKey(name: 'pant_bottom_round') double? pantBottomRound,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _ChudiMeasurement;

  factory ChudiMeasurement.fromJson(Map<String, dynamic> json) =>
      _$ChudiMeasurementFromJson(json);
}

