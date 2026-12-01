// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminUserPatch extends AdminUserPatch {
  @override
  final bool isDisabled;

  factory _$AdminUserPatch([void Function(AdminUserPatchBuilder)? updates]) =>
      (AdminUserPatchBuilder()..update(updates))._build();

  _$AdminUserPatch._({required this.isDisabled}) : super._();
  @override
  AdminUserPatch rebuild(void Function(AdminUserPatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminUserPatchBuilder toBuilder() => AdminUserPatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminUserPatch && isDisabled == other.isDisabled;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, isDisabled.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminUserPatch')
          ..add('isDisabled', isDisabled))
        .toString();
  }
}

class AdminUserPatchBuilder
    implements Builder<AdminUserPatch, AdminUserPatchBuilder> {
  _$AdminUserPatch? _$v;

  bool? _isDisabled;
  bool? get isDisabled => _$this._isDisabled;
  set isDisabled(bool? isDisabled) => _$this._isDisabled = isDisabled;

  AdminUserPatchBuilder() {
    AdminUserPatch._defaults(this);
  }

  AdminUserPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _isDisabled = $v.isDisabled;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminUserPatch other) {
    _$v = other as _$AdminUserPatch;
  }

  @override
  void update(void Function(AdminUserPatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminUserPatch build() => _build();

  _$AdminUserPatch _build() {
    final _$result = _$v ??
        _$AdminUserPatch._(
          isDisabled: BuiltValueNullFieldError.checkNotNull(
              isDisabled, r'AdminUserPatch', 'isDisabled'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
