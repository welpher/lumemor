// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_label_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PersonLabelResponse extends PersonLabelResponse {
  @override
  final String clusterId;
  @override
  final String name;

  factory _$PersonLabelResponse(
          [void Function(PersonLabelResponseBuilder)? updates]) =>
      (PersonLabelResponseBuilder()..update(updates))._build();

  _$PersonLabelResponse._({required this.clusterId, required this.name})
      : super._();
  @override
  PersonLabelResponse rebuild(
          void Function(PersonLabelResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PersonLabelResponseBuilder toBuilder() =>
      PersonLabelResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PersonLabelResponse &&
        clusterId == other.clusterId &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clusterId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PersonLabelResponse')
          ..add('clusterId', clusterId)
          ..add('name', name))
        .toString();
  }
}

class PersonLabelResponseBuilder
    implements Builder<PersonLabelResponse, PersonLabelResponseBuilder> {
  _$PersonLabelResponse? _$v;

  String? _clusterId;
  String? get clusterId => _$this._clusterId;
  set clusterId(String? clusterId) => _$this._clusterId = clusterId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  PersonLabelResponseBuilder() {
    PersonLabelResponse._defaults(this);
  }

  PersonLabelResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clusterId = $v.clusterId;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PersonLabelResponse other) {
    _$v = other as _$PersonLabelResponse;
  }

  @override
  void update(void Function(PersonLabelResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PersonLabelResponse build() => _build();

  _$PersonLabelResponse _build() {
    final _$result = _$v ??
        _$PersonLabelResponse._(
          clusterId: BuiltValueNullFieldError.checkNotNull(
              clusterId, r'PersonLabelResponse', 'clusterId'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PersonLabelResponse', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
