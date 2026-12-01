// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_model200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DeleteModel200Response extends DeleteModel200Response {
  @override
  final bool deleted;

  factory _$DeleteModel200Response(
          [void Function(DeleteModel200ResponseBuilder)? updates]) =>
      (DeleteModel200ResponseBuilder()..update(updates))._build();

  _$DeleteModel200Response._({required this.deleted}) : super._();
  @override
  DeleteModel200Response rebuild(
          void Function(DeleteModel200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DeleteModel200ResponseBuilder toBuilder() =>
      DeleteModel200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DeleteModel200Response && deleted == other.deleted;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, deleted.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DeleteModel200Response')
          ..add('deleted', deleted))
        .toString();
  }
}

class DeleteModel200ResponseBuilder
    implements Builder<DeleteModel200Response, DeleteModel200ResponseBuilder> {
  _$DeleteModel200Response? _$v;

  bool? _deleted;
  bool? get deleted => _$this._deleted;
  set deleted(bool? deleted) => _$this._deleted = deleted;

  DeleteModel200ResponseBuilder() {
    DeleteModel200Response._defaults(this);
  }

  DeleteModel200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _deleted = $v.deleted;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DeleteModel200Response other) {
    _$v = other as _$DeleteModel200Response;
  }

  @override
  void update(void Function(DeleteModel200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DeleteModel200Response build() => _build();

  _$DeleteModel200Response _build() {
    final _$result = _$v ??
        _$DeleteModel200Response._(
          deleted: BuiltValueNullFieldError.checkNotNull(
              deleted, r'DeleteModel200Response', 'deleted'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
