// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_assets_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TagAssetsRequest extends TagAssetsRequest {
  @override
  final BuiltList<String> assetIds;

  factory _$TagAssetsRequest(
          [void Function(TagAssetsRequestBuilder)? updates]) =>
      (TagAssetsRequestBuilder()..update(updates))._build();

  _$TagAssetsRequest._({required this.assetIds}) : super._();
  @override
  TagAssetsRequest rebuild(void Function(TagAssetsRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TagAssetsRequestBuilder toBuilder() =>
      TagAssetsRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TagAssetsRequest && assetIds == other.assetIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TagAssetsRequest')
          ..add('assetIds', assetIds))
        .toString();
  }
}

class TagAssetsRequestBuilder
    implements Builder<TagAssetsRequest, TagAssetsRequestBuilder> {
  _$TagAssetsRequest? _$v;

  ListBuilder<String>? _assetIds;
  ListBuilder<String> get assetIds =>
      _$this._assetIds ??= ListBuilder<String>();
  set assetIds(ListBuilder<String>? assetIds) => _$this._assetIds = assetIds;

  TagAssetsRequestBuilder() {
    TagAssetsRequest._defaults(this);
  }

  TagAssetsRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetIds = $v.assetIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TagAssetsRequest other) {
    _$v = other as _$TagAssetsRequest;
  }

  @override
  void update(void Function(TagAssetsRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TagAssetsRequest build() => _build();

  _$TagAssetsRequest _build() {
    _$TagAssetsRequest _$result;
    try {
      _$result = _$v ??
          _$TagAssetsRequest._(
            assetIds: assetIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'assetIds';
        assetIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TagAssetsRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
