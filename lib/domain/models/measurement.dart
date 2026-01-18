import 'package:freezed_annotation/freezed_annotation.dart';

part 'measurement.freezed.dart';
part 'measurement.g.dart';

enum MeasurementType { all, chudi, blouse, maxi }

extension MeasurementTypeExtension on MeasurementType {
  String get value {
    switch (this) {
      case MeasurementType.all:
        return 'ALL';
      case MeasurementType.chudi:
        return 'CHUDI';
      case MeasurementType.blouse:
        return 'BLOUSE';
      case MeasurementType.maxi:
        return 'MAXI';
    }
  }

  static MeasurementType fromString(String value) {
    switch (value.toUpperCase()) {
      case 'ALL':
        return MeasurementType.all;
      case 'CHUDI':
        return MeasurementType.chudi;
      case 'BLOUSE':
        return MeasurementType.blouse;
      case 'MAXI':
        return MeasurementType.maxi;
      default:
        return MeasurementType.all;
    }
  }
}

class MeasurementTypeConverter implements JsonConverter<MeasurementType, String> {
  const MeasurementTypeConverter();

  @override
  MeasurementType fromJson(String json) {
    return MeasurementTypeExtension.fromString(json);
  }

  @override
  String toJson(MeasurementType object) {
    return object.value;
  }
}

@freezed
class Measurement with _$Measurement {
  const factory Measurement({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'customer_id') required String customerId,
    @MeasurementTypeConverter()
    @JsonKey(name: 'measurement_type')
    required MeasurementType measurementType,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Measurement;

  factory Measurement.fromJson(Map<String, dynamic> json) =>
      _$MeasurementFromJson(json);
}

class MeasurementSummary {
  final String id;
  final MeasurementType measurementType;

  const MeasurementSummary({
    required this.id,
    required this.measurementType,
  });

  factory MeasurementSummary.fromJson(Map<String, dynamic> json) {
    return MeasurementSummary(
      id: json['id'] as String,
      measurementType:
          MeasurementTypeExtension.fromString(json['measurement_type'] as String),
    );
  }
}

