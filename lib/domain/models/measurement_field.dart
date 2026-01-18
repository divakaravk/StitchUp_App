import 'package:freezed_annotation/freezed_annotation.dart';

part 'measurement_field.freezed.dart';

@freezed
class MeasurementField with _$MeasurementField {
  const factory MeasurementField({
    required String key,
    required String label,
    required String category,
    @Default(false) bool isRequired,
  }) = _MeasurementField;
}

