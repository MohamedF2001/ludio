// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reading_progress_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ReadingProgressEntity {
  int get bookId => throw _privateConstructorUsedError;
  int get currentPage => throw _privateConstructorUsedError;
  int get totalPages => throw _privateConstructorUsedError;
  DateTime get lastReadAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ReadingProgressEntityCopyWith<ReadingProgressEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReadingProgressEntityCopyWith<$Res> {
  factory $ReadingProgressEntityCopyWith(ReadingProgressEntity value,
          $Res Function(ReadingProgressEntity) then) =
      _$ReadingProgressEntityCopyWithImpl<$Res, ReadingProgressEntity>;
  @useResult
  $Res call({int bookId, int currentPage, int totalPages, DateTime lastReadAt});
}

/// @nodoc
class _$ReadingProgressEntityCopyWithImpl<$Res,
        $Val extends ReadingProgressEntity>
    implements $ReadingProgressEntityCopyWith<$Res> {
  _$ReadingProgressEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? bookId = null,
    Object? currentPage = null,
    Object? totalPages = null,
    Object? lastReadAt = null,
  }) {
    return _then(_value.copyWith(
      bookId: null == bookId
          ? _value.bookId
          : bookId // ignore: cast_nullable_to_non_nullable
              as int,
      currentPage: null == currentPage
          ? _value.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      totalPages: null == totalPages
          ? _value.totalPages
          : totalPages // ignore: cast_nullable_to_non_nullable
              as int,
      lastReadAt: null == lastReadAt
          ? _value.lastReadAt
          : lastReadAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReadingProgressEntityImplCopyWith<$Res>
    implements $ReadingProgressEntityCopyWith<$Res> {
  factory _$$ReadingProgressEntityImplCopyWith(
          _$ReadingProgressEntityImpl value,
          $Res Function(_$ReadingProgressEntityImpl) then) =
      __$$ReadingProgressEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int bookId, int currentPage, int totalPages, DateTime lastReadAt});
}

/// @nodoc
class __$$ReadingProgressEntityImplCopyWithImpl<$Res>
    extends _$ReadingProgressEntityCopyWithImpl<$Res,
        _$ReadingProgressEntityImpl>
    implements _$$ReadingProgressEntityImplCopyWith<$Res> {
  __$$ReadingProgressEntityImplCopyWithImpl(_$ReadingProgressEntityImpl _value,
      $Res Function(_$ReadingProgressEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? bookId = null,
    Object? currentPage = null,
    Object? totalPages = null,
    Object? lastReadAt = null,
  }) {
    return _then(_$ReadingProgressEntityImpl(
      bookId: null == bookId
          ? _value.bookId
          : bookId // ignore: cast_nullable_to_non_nullable
              as int,
      currentPage: null == currentPage
          ? _value.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      totalPages: null == totalPages
          ? _value.totalPages
          : totalPages // ignore: cast_nullable_to_non_nullable
              as int,
      lastReadAt: null == lastReadAt
          ? _value.lastReadAt
          : lastReadAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$ReadingProgressEntityImpl extends _ReadingProgressEntity {
  const _$ReadingProgressEntityImpl(
      {required this.bookId,
      required this.currentPage,
      required this.totalPages,
      required this.lastReadAt})
      : super._();

  @override
  final int bookId;
  @override
  final int currentPage;
  @override
  final int totalPages;
  @override
  final DateTime lastReadAt;

  @override
  String toString() {
    return 'ReadingProgressEntity(bookId: $bookId, currentPage: $currentPage, totalPages: $totalPages, lastReadAt: $lastReadAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReadingProgressEntityImpl &&
            (identical(other.bookId, bookId) || other.bookId == bookId) &&
            (identical(other.currentPage, currentPage) ||
                other.currentPage == currentPage) &&
            (identical(other.totalPages, totalPages) ||
                other.totalPages == totalPages) &&
            (identical(other.lastReadAt, lastReadAt) ||
                other.lastReadAt == lastReadAt));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, bookId, currentPage, totalPages, lastReadAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReadingProgressEntityImplCopyWith<_$ReadingProgressEntityImpl>
      get copyWith => __$$ReadingProgressEntityImplCopyWithImpl<
          _$ReadingProgressEntityImpl>(this, _$identity);
}

abstract class _ReadingProgressEntity extends ReadingProgressEntity {
  const factory _ReadingProgressEntity(
      {required final int bookId,
      required final int currentPage,
      required final int totalPages,
      required final DateTime lastReadAt}) = _$ReadingProgressEntityImpl;
  const _ReadingProgressEntity._() : super._();

  @override
  int get bookId;
  @override
  int get currentPage;
  @override
  int get totalPages;
  @override
  DateTime get lastReadAt;
  @override
  @JsonKey(ignore: true)
  _$$ReadingProgressEntityImplCopyWith<_$ReadingProgressEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
