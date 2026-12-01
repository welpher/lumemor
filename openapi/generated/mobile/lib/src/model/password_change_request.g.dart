// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_change_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PasswordChangeRequest extends PasswordChangeRequest {
  @override
  final String current;
  @override
  final String next;

  factory _$PasswordChangeRequest(
          [void Function(PasswordChangeRequestBuilder)? updates]) =>
      (PasswordChangeRequestBuilder()..update(updates))._build();

  _$PasswordChangeRequest._({required this.current, required this.next})
      : super._();
  @override
  PasswordChangeRequest rebuild(
          void Function(PasswordChangeRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PasswordChangeRequestBuilder toBuilder() =>
      PasswordChangeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PasswordChangeRequest &&
        current == other.current &&
        next == other.next;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, current.hashCode);
    _$hash = $jc(_$hash, next.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PasswordChangeRequest')
          ..add('current', current)
          ..add('next', next))
        .toString();
  }
}

class PasswordChangeRequestBuilder
    implements Builder<PasswordChangeRequest, PasswordChangeRequestBuilder> {
  _$PasswordChangeRequest? _$v;

  String? _current;
  String? get current => _$this._current;
  set current(String? current) => _$this._current = current;

  String? _next;
  String? get next => _$this._next;
  set next(String? next) => _$this._next = next;

  PasswordChangeRequestBuilder() {
    PasswordChangeRequest._defaults(this);
  }

  PasswordChangeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _current = $v.current;
      _next = $v.next;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PasswordChangeRequest other) {
    _$v = other as _$PasswordChangeRequest;
  }

  @override
  void update(void Function(PasswordChangeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PasswordChangeRequest build() => _build();

  _$PasswordChangeRequest _build() {
    final _$result = _$v ??
        _$PasswordChangeRequest._(
          current: BuiltValueNullFieldError.checkNotNull(
              current, r'PasswordChangeRequest', 'current'),
          next: BuiltValueNullFieldError.checkNotNull(
              next, r'PasswordChangeRequest', 'next'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
