// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merge_people_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MergePeopleResponse extends MergePeopleResponse {
  @override
  final String survivingClusterId;
  @override
  final BuiltList<String> mergedClusterIds;

  factory _$MergePeopleResponse(
          [void Function(MergePeopleResponseBuilder)? updates]) =>
      (MergePeopleResponseBuilder()..update(updates))._build();

  _$MergePeopleResponse._(
      {required this.survivingClusterId, required this.mergedClusterIds})
      : super._();
  @override
  MergePeopleResponse rebuild(
          void Function(MergePeopleResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MergePeopleResponseBuilder toBuilder() =>
      MergePeopleResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MergePeopleResponse &&
        survivingClusterId == other.survivingClusterId &&
        mergedClusterIds == other.mergedClusterIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, survivingClusterId.hashCode);
    _$hash = $jc(_$hash, mergedClusterIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MergePeopleResponse')
          ..add('survivingClusterId', survivingClusterId)
          ..add('mergedClusterIds', mergedClusterIds))
        .toString();
  }
}

class MergePeopleResponseBuilder
    implements Builder<MergePeopleResponse, MergePeopleResponseBuilder> {
  _$MergePeopleResponse? _$v;

  String? _survivingClusterId;
  String? get survivingClusterId => _$this._survivingClusterId;
  set survivingClusterId(String? survivingClusterId) =>
      _$this._survivingClusterId = survivingClusterId;

  ListBuilder<String>? _mergedClusterIds;
  ListBuilder<String> get mergedClusterIds =>
      _$this._mergedClusterIds ??= ListBuilder<String>();
  set mergedClusterIds(ListBuilder<String>? mergedClusterIds) =>
      _$this._mergedClusterIds = mergedClusterIds;

  MergePeopleResponseBuilder() {
    MergePeopleResponse._defaults(this);
  }

  MergePeopleResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _survivingClusterId = $v.survivingClusterId;
      _mergedClusterIds = $v.mergedClusterIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MergePeopleResponse other) {
    _$v = other as _$MergePeopleResponse;
  }

  @override
  void update(void Function(MergePeopleResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MergePeopleResponse build() => _build();

  _$MergePeopleResponse _build() {
    _$MergePeopleResponse _$result;
    try {
      _$result = _$v ??
          _$MergePeopleResponse._(
            survivingClusterId: BuiltValueNullFieldError.checkNotNull(
                survivingClusterId,
                r'MergePeopleResponse',
                'survivingClusterId'),
            mergedClusterIds: mergedClusterIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'mergedClusterIds';
        mergedClusterIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MergePeopleResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
