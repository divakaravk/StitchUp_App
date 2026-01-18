// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'measurement_field.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$MeasurementField {
  String get key => throw _privateConstructorUsedError;
  String get label => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  bool get isRequired => throw _privateConstructorUsedError;

  /// Create a copy of MeasurementField
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MeasurementFieldCopyWith<MeasurementField> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MeasurementFieldCopyWith<$Res> {
  factory $MeasurementFieldCopyWith(
    MeasurementField value,
    $Res Function(MeasurementField) then,
  ) = _$MeasurementFieldCopyWithImpl<$Res, MeasurementField>;
  @useResult
  $Res call({String key, String label, String category, bool isRequired});
}

/// @nodoc
class _$MeasurementFieldCopyWithImpl<$Res, $Val extends MeasurementField>
    implements $MeasurementFieldCopyWith<$Res> {
  _$MeasurementFieldCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MeasurementField
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? key = null,
    Object? label = null,
    Object? category = null,
    Object? isRequired = null,
  }) {
    return _then(
      _value.copyWith(
            key: null == key
                ? _value.key
                : key // ignore: cast_nullable_to_non_nullable
                      as String,
            label: null == label
                ? _value.label
                : label // ignore: cast_nullable_to_non_nullable
                      as String,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            isRequired: null == isRequired
                ? _value.isRequired
                : isRequired // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MeasurementFieldImplCopyWith<$Res>
    implements $MeasurementFieldCopyWith<$Res> {
  factory _$$MeasurementFieldImplCopyWith(
    _$MeasurementFieldImpl value,
    $Res Function(_$MeasurementFieldImpl) then,
  ) = __$$MeasurementFieldImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String key, String label, String category, bool isRequired});
}

/// @nodoc
class __$$MeasurementFieldImplCopyWithImpl<$Res>
    extends _$MeasurementFieldCopyWithImpl<$Res, _$MeasurementFieldImpl>
    implements _$$MeasurementFieldImplCopyWith<$Res> {
  __$$MeasurementFieldImplCopyWithImpl(
    _$MeasurementFieldImpl _value,
    $Res Function(_$MeasurementFieldImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MeasurementField
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? key = null,
    Object? label = null,
    Object? category = null,
    Object? isRequired = null,
  }) {
    return _then(
      _$MeasurementFieldImpl(
        key: null == key
            ? _value.key
            : key // ignore: cast_nullable_to_non_nullable
                  as String,
        label: null == label
            ? _value.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        isRequired: null == isRequired
            ? _value.isRequired
            : isRequired // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$MeasurementFieldImpl implements _MeasurementField {
  const _$MeasurementFieldImpl({
    required this.key,
    required this.label,
    required this.category,
    this.isRequired = false,
  });

  @override
  final String key;
  @override
  final String label;
  @override
  final String category;
  @override
  @JsonKey()
  final bool isRequired;

  @override
  String toString() {
    return 'MeasurementField(key: $key, label: $label, category: $category, isRequired: $isRequired)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MeasurementFieldImpl &&
            (identical(other.key, key) || other.key == key) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.isRequired, isRequired) ||
                other.isRequired == isRequired));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, key, label, category, isRequired);

  /// Create a copy of MeasurementField
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MeasurementFieldImplCopyWith<_$MeasurementFieldImpl> get copyWith =>
      __$$MeasurementFieldImplCopyWithImpl<_$MeasurementFieldImpl>(
        this,
        _$identity,
      );
}

abstract class _MeasurementField implements MeasurementField {
  const factory _MeasurementField({
    required final String key,
    required final String label,
    required final String category,
    final bool isRequired,
  }) = _$MeasurementFieldImpl;

  @override
  String get key;
  @override
  String get label;
  @override
  String get category;
  @override
  bool get isRequired;

  /// Create a copy of MeasurementField
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MeasurementFieldImplCopyWith<_$MeasurementFieldImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
