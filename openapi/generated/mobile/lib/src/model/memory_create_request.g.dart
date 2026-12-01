// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemoryCreateRequest extends MemoryCreateRequest {
  @override
  final String title;
  @override
  final BuiltList<String>? audience;

  factory _$MemoryCreateRequest(
          [void Function(MemoryCreateRequestBuilder)? updates]) =>
      (MemoryCreateRequestBuilder()..update(updates))._build();

  _$MemoryCreateRequest._({required this.title, this.audience}) : super._();
  @override
  MemoryCreateRequest rebuild(
          void Function(MemoryCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemoryCreateRequestBuilder toBuilder() =>
      MemoryCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemoryCreateRequest &&
        title == other.title &&
        audience == other.audience;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, audience.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemoryCreateRequest')
          ..add('title', title)
          ..add('audience', audience))
        .toString();
  }
}

class MemoryCreateRequestBuilder
    implements Builder<MemoryCreateRequest, MemoryCreateRequestBuilder> {
  _$MemoryCreateRequest? _$v;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ListBuilder<String>? _audience;
  ListBuilder<String> get audience =>
      _$this._audience ??= ListBuilder<String>();
  set audience(ListBuilder<String>? audience) => _$this._audience = audience;

  MemoryCreateRequestBuilder() {
    MemoryCreateRequest._defaults(this);
  }

  MemoryCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _title = $v.title;
      _audience = $v.audience?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemoryCreateRequest other) {
    _$v = other as _$MemoryCreateRequest;
  }

  @override
  void update(void Function(MemoryCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemoryCreateRequest build() => _build();

  _$MemoryCreateRequest _build() {
    _$MemoryCreateRequest _$result;
    try {
      _$result = _$v ??
          _$MemoryCreateRequest._(
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'MemoryCreateRequest', 'title'),
            audience: _audience?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'audience';
        _audience?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MemoryCreateRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
