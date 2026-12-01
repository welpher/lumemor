// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_name_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TagNameRequest extends TagNameRequest {
  @override
  final String name;

  factory _$TagNameRequest([void Function(TagNameRequestBuilder)? updates]) =>
      (TagNameRequestBuilder()..update(updates))._build();

  _$TagNameRequest._({required this.name}) : super._();
  @override
  TagNameRequest rebuild(void Function(TagNameRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TagNameRequestBuilder toBuilder() => TagNameRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TagNameRequest && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TagNameRequest')..add('name', name))
        .toString();
  }
}

class TagNameRequestBuilder
    implements Builder<TagNameRequest, TagNameRequestBuilder> {
  _$TagNameRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  TagNameRequestBuilder() {
    TagNameRequest._defaults(this);
  }

  TagNameRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TagNameRequest other) {
    _$v = other as _$TagNameRequest;
  }

  @override
  void update(void Function(TagNameRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TagNameRequest build() => _build();

  _$TagNameRequest _build() {
    final _$result = _$v ??
        _$TagNameRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'TagNameRequest', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
