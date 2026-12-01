// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remove_tag_assets_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RemoveTagAssetsResponse extends RemoveTagAssetsResponse {
  @override
  final int removed;
  @override
  final int skipped;

  factory _$RemoveTagAssetsResponse(
          [void Function(RemoveTagAssetsResponseBuilder)? updates]) =>
      (RemoveTagAssetsResponseBuilder()..update(updates))._build();

  _$RemoveTagAssetsResponse._({required this.removed, required this.skipped})
      : super._();
  @override
  RemoveTagAssetsResponse rebuild(
          void Function(RemoveTagAssetsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RemoveTagAssetsResponseBuilder toBuilder() =>
      RemoveTagAssetsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RemoveTagAssetsResponse &&
        removed == other.removed &&
        skipped == other.skipped;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, removed.hashCode);
    _$hash = $jc(_$hash, skipped.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RemoveTagAssetsResponse')
          ..add('removed', removed)
          ..add('skipped', skipped))
        .toString();
  }
}

class RemoveTagAssetsResponseBuilder
    implements
        Builder<RemoveTagAssetsResponse, RemoveTagAssetsResponseBuilder> {
  _$RemoveTagAssetsResponse? _$v;

  int? _removed;
  int? get removed => _$this._removed;
  set removed(int? removed) => _$this._removed = removed;

  int? _skipped;
  int? get skipped => _$this._skipped;
  set skipped(int? skipped) => _$this._skipped = skipped;

  RemoveTagAssetsResponseBuilder() {
    RemoveTagAssetsResponse._defaults(this);
  }

  RemoveTagAssetsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _removed = $v.removed;
      _skipped = $v.skipped;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RemoveTagAssetsResponse other) {
    _$v = other as _$RemoveTagAssetsResponse;
  }

  @override
  void update(void Function(RemoveTagAssetsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RemoveTagAssetsResponse build() => _build();

  _$RemoveTagAssetsResponse _build() {
    final _$result = _$v ??
        _$RemoveTagAssetsResponse._(
          removed: BuiltValueNullFieldError.checkNotNull(
              removed, r'RemoveTagAssetsResponse', 'removed'),
          skipped: BuiltValueNullFieldError.checkNotNull(
              skipped, r'RemoveTagAssetsResponse', 'skipped'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
