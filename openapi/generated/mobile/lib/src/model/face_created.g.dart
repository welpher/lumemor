// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_created.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FaceCreated extends FaceCreated {
  @override
  final String id;
  @override
  final String thumbnail;

  factory _$FaceCreated([void Function(FaceCreatedBuilder)? updates]) =>
      (FaceCreatedBuilder()..update(updates))._build();

  _$FaceCreated._({required this.id, required this.thumbnail}) : super._();
  @override
  FaceCreated rebuild(void Function(FaceCreatedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FaceCreatedBuilder toBuilder() => FaceCreatedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FaceCreated &&
        id == other.id &&
        thumbnail == other.thumbnail;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, thumbnail.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FaceCreated')
          ..add('id', id)
          ..add('thumbnail', thumbnail))
        .toString();
  }
}

class FaceCreatedBuilder implements Builder<FaceCreated, FaceCreatedBuilder> {
  _$FaceCreated? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _thumbnail;
  String? get thumbnail => _$this._thumbnail;
  set thumbnail(String? thumbnail) => _$this._thumbnail = thumbnail;

  FaceCreatedBuilder() {
    FaceCreated._defaults(this);
  }

  FaceCreatedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _thumbnail = $v.thumbnail;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FaceCreated other) {
    _$v = other as _$FaceCreated;
  }

  @override
  void update(void Function(FaceCreatedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FaceCreated build() => _build();

  _$FaceCreated _build() {
    final _$result = _$v ??
        _$FaceCreated._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'FaceCreated', 'id'),
          thumbnail: BuiltValueNullFieldError.checkNotNull(
              thumbnail, r'FaceCreated', 'thumbnail'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
