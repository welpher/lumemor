// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_tag_assets_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AddTagAssetsResponse extends AddTagAssetsResponse {
  @override
  final int added;
  @override
  final int skipped;

  factory _$AddTagAssetsResponse(
          [void Function(AddTagAssetsResponseBuilder)? updates]) =>
      (AddTagAssetsResponseBuilder()..update(updates))._build();

  _$AddTagAssetsResponse._({required this.added, required this.skipped})
      : super._();
  @override
  AddTagAssetsResponse rebuild(
          void Function(AddTagAssetsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AddTagAssetsResponseBuilder toBuilder() =>
      AddTagAssetsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AddTagAssetsResponse &&
        added == other.added &&
        skipped == other.skipped;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, added.hashCode);
    _$hash = $jc(_$hash, skipped.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AddTagAssetsResponse')
          ..add('added', added)
          ..add('skipped', skipped))
        .toString();
  }
}

class AddTagAssetsResponseBuilder
    implements Builder<AddTagAssetsResponse, AddTagAssetsResponseBuilder> {
  _$AddTagAssetsResponse? _$v;

  int? _added;
  int? get added => _$this._added;
  set added(int? added) => _$this._added = added;

  int? _skipped;
  int? get skipped => _$this._skipped;
  set skipped(int? skipped) => _$this._skipped = skipped;

  AddTagAssetsResponseBuilder() {
    AddTagAssetsResponse._defaults(this);
  }

  AddTagAssetsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _added = $v.added;
      _skipped = $v.skipped;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AddTagAssetsResponse other) {
    _$v = other as _$AddTagAssetsResponse;
  }

  @override
  void update(void Function(AddTagAssetsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AddTagAssetsResponse build() => _build();

  _$AddTagAssetsResponse _build() {
    final _$result = _$v ??
        _$AddTagAssetsResponse._(
          added: BuiltValueNullFieldError.checkNotNull(
              added, r'AddTagAssetsResponse', 'added'),
          skipped: BuiltValueNullFieldError.checkNotNull(
              skipped, r'AddTagAssetsResponse', 'skipped'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
