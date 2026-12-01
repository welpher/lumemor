// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merge_people_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MergePeopleRequest extends MergePeopleRequest {
  @override
  final BuiltList<String> sourceClusterIds;
  @override
  final String targetClusterId;

  factory _$MergePeopleRequest(
          [void Function(MergePeopleRequestBuilder)? updates]) =>
      (MergePeopleRequestBuilder()..update(updates))._build();

  _$MergePeopleRequest._(
      {required this.sourceClusterIds, required this.targetClusterId})
      : super._();
  @override
  MergePeopleRequest rebuild(
          void Function(MergePeopleRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MergePeopleRequestBuilder toBuilder() =>
      MergePeopleRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MergePeopleRequest &&
        sourceClusterIds == other.sourceClusterIds &&
        targetClusterId == other.targetClusterId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, sourceClusterIds.hashCode);
    _$hash = $jc(_$hash, targetClusterId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MergePeopleRequest')
          ..add('sourceClusterIds', sourceClusterIds)
          ..add('targetClusterId', targetClusterId))
        .toString();
  }
}

class MergePeopleRequestBuilder
    implements Builder<MergePeopleRequest, MergePeopleRequestBuilder> {
  _$MergePeopleRequest? _$v;

  ListBuilder<String>? _sourceClusterIds;
  ListBuilder<String> get sourceClusterIds =>
      _$this._sourceClusterIds ??= ListBuilder<String>();
  set sourceClusterIds(ListBuilder<String>? sourceClusterIds) =>
      _$this._sourceClusterIds = sourceClusterIds;

  String? _targetClusterId;
  String? get targetClusterId => _$this._targetClusterId;
  set targetClusterId(String? targetClusterId) =>
      _$this._targetClusterId = targetClusterId;

  MergePeopleRequestBuilder() {
    MergePeopleRequest._defaults(this);
  }

  MergePeopleRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _sourceClusterIds = $v.sourceClusterIds.toBuilder();
      _targetClusterId = $v.targetClusterId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MergePeopleRequest other) {
    _$v = other as _$MergePeopleRequest;
  }

  @override
  void update(void Function(MergePeopleRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MergePeopleRequest build() => _build();

  _$MergePeopleRequest _build() {
    _$MergePeopleRequest _$result;
    try {
      _$result = _$v ??
          _$MergePeopleRequest._(
            sourceClusterIds: sourceClusterIds.build(),
            targetClusterId: BuiltValueNullFieldError.checkNotNull(
                targetClusterId, r'MergePeopleRequest', 'targetClusterId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'sourceClusterIds';
        sourceClusterIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MergePeopleRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
