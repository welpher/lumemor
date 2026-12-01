// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_person_birthdate_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SetPersonBirthdateRequest extends SetPersonBirthdateRequest {
  @override
  final Date? birthDate;

  factory _$SetPersonBirthdateRequest(
          [void Function(SetPersonBirthdateRequestBuilder)? updates]) =>
      (SetPersonBirthdateRequestBuilder()..update(updates))._build();

  _$SetPersonBirthdateRequest._({this.birthDate}) : super._();
  @override
  SetPersonBirthdateRequest rebuild(
          void Function(SetPersonBirthdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SetPersonBirthdateRequestBuilder toBuilder() =>
      SetPersonBirthdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SetPersonBirthdateRequest && birthDate == other.birthDate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, birthDate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SetPersonBirthdateRequest')
          ..add('birthDate', birthDate))
        .toString();
  }
}

class SetPersonBirthdateRequestBuilder
    implements
        Builder<SetPersonBirthdateRequest, SetPersonBirthdateRequestBuilder> {
  _$SetPersonBirthdateRequest? _$v;

  Date? _birthDate;
  Date? get birthDate => _$this._birthDate;
  set birthDate(Date? birthDate) => _$this._birthDate = birthDate;

  SetPersonBirthdateRequestBuilder() {
    SetPersonBirthdateRequest._defaults(this);
  }

  SetPersonBirthdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _birthDate = $v.birthDate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SetPersonBirthdateRequest other) {
    _$v = other as _$SetPersonBirthdateRequest;
  }

  @override
  void update(void Function(SetPersonBirthdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SetPersonBirthdateRequest build() => _build();

  _$SetPersonBirthdateRequest _build() {
    final _$result = _$v ??
        _$SetPersonBirthdateRequest._(
          birthDate: birthDate,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
