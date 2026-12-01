// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_birthdate_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PersonBirthdateResponse extends PersonBirthdateResponse {
  @override
  final String clusterId;
  @override
  final Date? birthDate;

  factory _$PersonBirthdateResponse(
          [void Function(PersonBirthdateResponseBuilder)? updates]) =>
      (PersonBirthdateResponseBuilder()..update(updates))._build();

  _$PersonBirthdateResponse._({required this.clusterId, this.birthDate})
      : super._();
  @override
  PersonBirthdateResponse rebuild(
          void Function(PersonBirthdateResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PersonBirthdateResponseBuilder toBuilder() =>
      PersonBirthdateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PersonBirthdateResponse &&
        clusterId == other.clusterId &&
        birthDate == other.birthDate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clusterId.hashCode);
    _$hash = $jc(_$hash, birthDate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PersonBirthdateResponse')
          ..add('clusterId', clusterId)
          ..add('birthDate', birthDate))
        .toString();
  }
}

class PersonBirthdateResponseBuilder
    implements
        Builder<PersonBirthdateResponse, PersonBirthdateResponseBuilder> {
  _$PersonBirthdateResponse? _$v;

  String? _clusterId;
  String? get clusterId => _$this._clusterId;
  set clusterId(String? clusterId) => _$this._clusterId = clusterId;

  Date? _birthDate;
  Date? get birthDate => _$this._birthDate;
  set birthDate(Date? birthDate) => _$this._birthDate = birthDate;

  PersonBirthdateResponseBuilder() {
    PersonBirthdateResponse._defaults(this);
  }

  PersonBirthdateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clusterId = $v.clusterId;
      _birthDate = $v.birthDate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PersonBirthdateResponse other) {
    _$v = other as _$PersonBirthdateResponse;
  }

  @override
  void update(void Function(PersonBirthdateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PersonBirthdateResponse build() => _build();

  _$PersonBirthdateResponse _build() {
    final _$result = _$v ??
        _$PersonBirthdateResponse._(
          clusterId: BuiltValueNullFieldError.checkNotNull(
              clusterId, r'PersonBirthdateResponse', 'clusterId'),
          birthDate: birthDate,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
