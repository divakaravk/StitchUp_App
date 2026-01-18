// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chudi_measurement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ChudiMeasurement _$ChudiMeasurementFromJson(Map<String, dynamic> json) {
  return _ChudiMeasurement.fromJson(json);
}

/// @nodoc
mixin _$ChudiMeasurement {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'measurement_id')
  String get measurementId => throw _privateConstructorUsedError; // Top measurements
  @JsonKey(name: 'top_length')
  double? get topLength => throw _privateConstructorUsedError;
  double? get chest => throw _privateConstructorUsedError;
  double? get hip => throw _privateConstructorUsedError;
  double? get waist => throw _privateConstructorUsedError;
  @JsonKey(name: 'sleeve_length')
  double? get sleeveLength => throw _privateConstructorUsedError;
  @JsonKey(name: 'arm_hole')
  double? get armHole => throw _privateConstructorUsedError;
  @JsonKey(name: 'cap_height')
  double? get capHeight => throw _privateConstructorUsedError;
  @JsonKey(name: 'front_neck')
  double? get frontNeck => throw _privateConstructorUsedError;
  @JsonKey(name: 'back_neck')
  double? get backNeck => throw _privateConstructorUsedError;
  double? get shoulder =>
      throw _privateConstructorUsedError; // Pant measurements
  @JsonKey(name: 'pant_length')
  double? get pantLength => throw _privateConstructorUsedError;
  @JsonKey(name: 'pant_waist')
  double? get pantWaist => throw _privateConstructorUsedError;
  @JsonKey(name: 'pant_bottom_round')
  double? get pantBottomRound => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this ChudiMeasurement to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChudiMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChudiMeasurementCopyWith<ChudiMeasurement> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChudiMeasurementCopyWith<$Res> {
  factory $ChudiMeasurementCopyWith(
    ChudiMeasurement value,
    $Res Function(ChudiMeasurement) then,
  ) = _$ChudiMeasurementCopyWithImpl<$Res, ChudiMeasurement>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'measurement_id') String measurementId,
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
    @JsonKey(name: 'pant_length') double? pantLength,
    @JsonKey(name: 'pant_waist') double? pantWaist,
    @JsonKey(name: 'pant_bottom_round') double? pantBottomRound,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class _$ChudiMeasurementCopyWithImpl<$Res, $Val extends ChudiMeasurement>
    implements $ChudiMeasurementCopyWith<$Res> {
  _$ChudiMeasurementCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChudiMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? measurementId = null,
    Object? topLength = freezed,
    Object? chest = freezed,
    Object? hip = freezed,
    Object? waist = freezed,
    Object? sleeveLength = freezed,
    Object? armHole = freezed,
    Object? capHeight = freezed,
    Object? frontNeck = freezed,
    Object? backNeck = freezed,
    Object? shoulder = freezed,
    Object? pantLength = freezed,
    Object? pantWaist = freezed,
    Object? pantBottomRound = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            measurementId: null == measurementId
                ? _value.measurementId
                : measurementId // ignore: cast_nullable_to_non_nullable
                      as String,
            topLength: freezed == topLength
                ? _value.topLength
                : topLength // ignore: cast_nullable_to_non_nullable
                      as double?,
            chest: freezed == chest
                ? _value.chest
                : chest // ignore: cast_nullable_to_non_nullable
                      as double?,
            hip: freezed == hip
                ? _value.hip
                : hip // ignore: cast_nullable_to_non_nullable
                      as double?,
            waist: freezed == waist
                ? _value.waist
                : waist // ignore: cast_nullable_to_non_nullable
                      as double?,
            sleeveLength: freezed == sleeveLength
                ? _value.sleeveLength
                : sleeveLength // ignore: cast_nullable_to_non_nullable
                      as double?,
            armHole: freezed == armHole
                ? _value.armHole
                : armHole // ignore: cast_nullable_to_non_nullable
                      as double?,
            capHeight: freezed == capHeight
                ? _value.capHeight
                : capHeight // ignore: cast_nullable_to_non_nullable
                      as double?,
            frontNeck: freezed == frontNeck
                ? _value.frontNeck
                : frontNeck // ignore: cast_nullable_to_non_nullable
                      as double?,
            backNeck: freezed == backNeck
                ? _value.backNeck
                : backNeck // ignore: cast_nullable_to_non_nullable
                      as double?,
            shoulder: freezed == shoulder
                ? _value.shoulder
                : shoulder // ignore: cast_nullable_to_non_nullable
                      as double?,
            pantLength: freezed == pantLength
                ? _value.pantLength
                : pantLength // ignore: cast_nullable_to_non_nullable
                      as double?,
            pantWaist: freezed == pantWaist
                ? _value.pantWaist
                : pantWaist // ignore: cast_nullable_to_non_nullable
                      as double?,
            pantBottomRound: freezed == pantBottomRound
                ? _value.pantBottomRound
                : pantBottomRound // ignore: cast_nullable_to_non_nullable
                      as double?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChudiMeasurementImplCopyWith<$Res>
    implements $ChudiMeasurementCopyWith<$Res> {
  factory _$$ChudiMeasurementImplCopyWith(
    _$ChudiMeasurementImpl value,
    $Res Function(_$ChudiMeasurementImpl) then,
  ) = __$$ChudiMeasurementImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'measurement_id') String measurementId,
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
    @JsonKey(name: 'pant_length') double? pantLength,
    @JsonKey(name: 'pant_waist') double? pantWaist,
    @JsonKey(name: 'pant_bottom_round') double? pantBottomRound,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class __$$ChudiMeasurementImplCopyWithImpl<$Res>
    extends _$ChudiMeasurementCopyWithImpl<$Res, _$ChudiMeasurementImpl>
    implements _$$ChudiMeasurementImplCopyWith<$Res> {
  __$$ChudiMeasurementImplCopyWithImpl(
    _$ChudiMeasurementImpl _value,
    $Res Function(_$ChudiMeasurementImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChudiMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? measurementId = null,
    Object? topLength = freezed,
    Object? chest = freezed,
    Object? hip = freezed,
    Object? waist = freezed,
    Object? sleeveLength = freezed,
    Object? armHole = freezed,
    Object? capHeight = freezed,
    Object? frontNeck = freezed,
    Object? backNeck = freezed,
    Object? shoulder = freezed,
    Object? pantLength = freezed,
    Object? pantWaist = freezed,
    Object? pantBottomRound = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$ChudiMeasurementImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        measurementId: null == measurementId
            ? _value.measurementId
            : measurementId // ignore: cast_nullable_to_non_nullable
                  as String,
        topLength: freezed == topLength
            ? _value.topLength
            : topLength // ignore: cast_nullable_to_non_nullable
                  as double?,
        chest: freezed == chest
            ? _value.chest
            : chest // ignore: cast_nullable_to_non_nullable
                  as double?,
        hip: freezed == hip
            ? _value.hip
            : hip // ignore: cast_nullable_to_non_nullable
                  as double?,
        waist: freezed == waist
            ? _value.waist
            : waist // ignore: cast_nullable_to_non_nullable
                  as double?,
        sleeveLength: freezed == sleeveLength
            ? _value.sleeveLength
            : sleeveLength // ignore: cast_nullable_to_non_nullable
                  as double?,
        armHole: freezed == armHole
            ? _value.armHole
            : armHole // ignore: cast_nullable_to_non_nullable
                  as double?,
        capHeight: freezed == capHeight
            ? _value.capHeight
            : capHeight // ignore: cast_nullable_to_non_nullable
                  as double?,
        frontNeck: freezed == frontNeck
            ? _value.frontNeck
            : frontNeck // ignore: cast_nullable_to_non_nullable
                  as double?,
        backNeck: freezed == backNeck
            ? _value.backNeck
            : backNeck // ignore: cast_nullable_to_non_nullable
                  as double?,
        shoulder: freezed == shoulder
            ? _value.shoulder
            : shoulder // ignore: cast_nullable_to_non_nullable
                  as double?,
        pantLength: freezed == pantLength
            ? _value.pantLength
            : pantLength // ignore: cast_nullable_to_non_nullable
                  as double?,
        pantWaist: freezed == pantWaist
            ? _value.pantWaist
            : pantWaist // ignore: cast_nullable_to_non_nullable
                  as double?,
        pantBottomRound: freezed == pantBottomRound
            ? _value.pantBottomRound
            : pantBottomRound // ignore: cast_nullable_to_non_nullable
                  as double?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ChudiMeasurementImpl implements _ChudiMeasurement {
  const _$ChudiMeasurementImpl({
    required this.id,
    @JsonKey(name: 'measurement_id') required this.measurementId,
    @JsonKey(name: 'top_length') this.topLength,
    this.chest,
    this.hip,
    this.waist,
    @JsonKey(name: 'sleeve_length') this.sleeveLength,
    @JsonKey(name: 'arm_hole') this.armHole,
    @JsonKey(name: 'cap_height') this.capHeight,
    @JsonKey(name: 'front_neck') this.frontNeck,
    @JsonKey(name: 'back_neck') this.backNeck,
    this.shoulder,
    @JsonKey(name: 'pant_length') this.pantLength,
    @JsonKey(name: 'pant_waist') this.pantWaist,
    @JsonKey(name: 'pant_bottom_round') this.pantBottomRound,
    @JsonKey(name: 'created_at') this.createdAt,
    @JsonKey(name: 'updated_at') this.updatedAt,
  });

  factory _$ChudiMeasurementImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChudiMeasurementImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'measurement_id')
  final String measurementId;
  // Top measurements
  @override
  @JsonKey(name: 'top_length')
  final double? topLength;
  @override
  final double? chest;
  @override
  final double? hip;
  @override
  final double? waist;
  @override
  @JsonKey(name: 'sleeve_length')
  final double? sleeveLength;
  @override
  @JsonKey(name: 'arm_hole')
  final double? armHole;
  @override
  @JsonKey(name: 'cap_height')
  final double? capHeight;
  @override
  @JsonKey(name: 'front_neck')
  final double? frontNeck;
  @override
  @JsonKey(name: 'back_neck')
  final double? backNeck;
  @override
  final double? shoulder;
  // Pant measurements
  @override
  @JsonKey(name: 'pant_length')
  final double? pantLength;
  @override
  @JsonKey(name: 'pant_waist')
  final double? pantWaist;
  @override
  @JsonKey(name: 'pant_bottom_round')
  final double? pantBottomRound;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'ChudiMeasurement(id: $id, measurementId: $measurementId, topLength: $topLength, chest: $chest, hip: $hip, waist: $waist, sleeveLength: $sleeveLength, armHole: $armHole, capHeight: $capHeight, frontNeck: $frontNeck, backNeck: $backNeck, shoulder: $shoulder, pantLength: $pantLength, pantWaist: $pantWaist, pantBottomRound: $pantBottomRound, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChudiMeasurementImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.measurementId, measurementId) ||
                other.measurementId == measurementId) &&
            (identical(other.topLength, topLength) ||
                other.topLength == topLength) &&
            (identical(other.chest, chest) || other.chest == chest) &&
            (identical(other.hip, hip) || other.hip == hip) &&
            (identical(other.waist, waist) || other.waist == waist) &&
            (identical(other.sleeveLength, sleeveLength) ||
                other.sleeveLength == sleeveLength) &&
            (identical(other.armHole, armHole) || other.armHole == armHole) &&
            (identical(other.capHeight, capHeight) ||
                other.capHeight == capHeight) &&
            (identical(other.frontNeck, frontNeck) ||
                other.frontNeck == frontNeck) &&
            (identical(other.backNeck, backNeck) ||
                other.backNeck == backNeck) &&
            (identical(other.shoulder, shoulder) ||
                other.shoulder == shoulder) &&
            (identical(other.pantLength, pantLength) ||
                other.pantLength == pantLength) &&
            (identical(other.pantWaist, pantWaist) ||
                other.pantWaist == pantWaist) &&
            (identical(other.pantBottomRound, pantBottomRound) ||
                other.pantBottomRound == pantBottomRound) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    measurementId,
    topLength,
    chest,
    hip,
    waist,
    sleeveLength,
    armHole,
    capHeight,
    frontNeck,
    backNeck,
    shoulder,
    pantLength,
    pantWaist,
    pantBottomRound,
    createdAt,
    updatedAt,
  );

  /// Create a copy of ChudiMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChudiMeasurementImplCopyWith<_$ChudiMeasurementImpl> get copyWith =>
      __$$ChudiMeasurementImplCopyWithImpl<_$ChudiMeasurementImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ChudiMeasurementImplToJson(this);
  }
}

abstract class _ChudiMeasurement implements ChudiMeasurement {
  const factory _ChudiMeasurement({
    required final String id,
    @JsonKey(name: 'measurement_id') required final String measurementId,
    @JsonKey(name: 'top_length') final double? topLength,
    final double? chest,
    final double? hip,
    final double? waist,
    @JsonKey(name: 'sleeve_length') final double? sleeveLength,
    @JsonKey(name: 'arm_hole') final double? armHole,
    @JsonKey(name: 'cap_height') final double? capHeight,
    @JsonKey(name: 'front_neck') final double? frontNeck,
    @JsonKey(name: 'back_neck') final double? backNeck,
    final double? shoulder,
    @JsonKey(name: 'pant_length') final double? pantLength,
    @JsonKey(name: 'pant_waist') final double? pantWaist,
    @JsonKey(name: 'pant_bottom_round') final double? pantBottomRound,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
    @JsonKey(name: 'updated_at') final DateTime? updatedAt,
  }) = _$ChudiMeasurementImpl;

  factory _ChudiMeasurement.fromJson(Map<String, dynamic> json) =
      _$ChudiMeasurementImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'measurement_id')
  String get measurementId; // Top measurements
  @override
  @JsonKey(name: 'top_length')
  double? get topLength;
  @override
  double? get chest;
  @override
  double? get hip;
  @override
  double? get waist;
  @override
  @JsonKey(name: 'sleeve_length')
  double? get sleeveLength;
  @override
  @JsonKey(name: 'arm_hole')
  double? get armHole;
  @override
  @JsonKey(name: 'cap_height')
  double? get capHeight;
  @override
  @JsonKey(name: 'front_neck')
  double? get frontNeck;
  @override
  @JsonKey(name: 'back_neck')
  double? get backNeck;
  @override
  double? get shoulder; // Pant measurements
  @override
  @JsonKey(name: 'pant_length')
  double? get pantLength;
  @override
  @JsonKey(name: 'pant_waist')
  double? get pantWaist;
  @override
  @JsonKey(name: 'pant_bottom_round')
  double? get pantBottomRound;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt;

  /// Create a copy of ChudiMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChudiMeasurementImplCopyWith<_$ChudiMeasurementImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
