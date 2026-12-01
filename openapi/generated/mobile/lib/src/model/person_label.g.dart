// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_label.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PersonLabel extends PersonLabel {
  @override
  final String name;

  factory _$PersonLabel([void Function(PersonLabelBuilder)? updates]) =>
      (PersonLabelBuilder()..update(updates))._build();

  _$PersonLabel._({required this.name}) : super._();
  @override
  PersonLabel rebuild(void Function(PersonLabelBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PersonLabelBuilder toBuilder() => PersonLabelBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PersonLabel && name == other.name;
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
    return (newBuiltValueToStringHelper(r'PersonLabel')..add('name', name))
        .toString();
  }
}

class PersonLabelBuilder implements Builder<PersonLabel, PersonLabelBuilder> {
  _$PersonLabel? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  PersonLabelBuilder() {
    PersonLabel._defaults(this);
  }

  PersonLabelBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PersonLabel other) {
    _$v = other as _$PersonLabel;
  }

  @override
  void update(void Function(PersonLabelBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PersonLabel build() => _build();

  _$PersonLabel _build() {
    final _$result = _$v ??
        _$PersonLabel._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PersonLabel', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
