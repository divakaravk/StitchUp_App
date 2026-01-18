import 'package:freezed_annotation/freezed_annotation.dart';

part 'maxi_measurement.freezed.dart';
part 'maxi_measurement.g.dart';

@freezed
class MaxiMeasurement with _$MaxiMeasurement {
  const factory MaxiMeasurement({
    required String id,
    @JsonKey(name: 'measurement_id') required String measurementId,
    @JsonKey(name: 'full_height') double? fullHeight,
    @JsonKey(name: 'top_length') double? topLength,
    double? chest,
    double? hip,
    double? waist,
    @JsonKey(name: 'sleeve_length') double? sleeveLength,
    @JsonKey(name: 'arm_hole') double? armHole,
    @JsonKey(name: 'bottom_round') double? bottomRound,
    @JsonKey(name: 'cap_height') double? capHeight,
    @JsonKey(name: 'front_neck') double? frontNeck,
    @JsonKey(name: 'back_neck') double? backNeck,
    @JsonKey(name: 'neck_width') double? neckWidth,
    double? shoulder,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _MaxiMeasurement;

  factory MaxiMeasurement.fromJson(Map<String, dynamic> json) =>
      _$MaxiMeasurementFromJson(json);
}

