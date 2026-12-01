// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unnamed_clusters_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UnnamedClustersResponse extends UnnamedClustersResponse {
  @override
  final BuiltList<UnnamedClusterSummary> items;
  @override
  final String? nextCursor;
  @override
  final int totalCount;

  factory _$UnnamedClustersResponse(
          [void Function(UnnamedClustersResponseBuilder)? updates]) =>
      (UnnamedClustersResponseBuilder()..update(updates))._build();

  _$UnnamedClustersResponse._(
      {required this.items, this.nextCursor, required this.totalCount})
      : super._();
  @override
  UnnamedClustersResponse rebuild(
          void Function(UnnamedClustersResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UnnamedClustersResponseBuilder toBuilder() =>
      UnnamedClustersResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UnnamedClustersResponse &&
        items == other.items &&
        nextCursor == other.nextCursor &&
        totalCount == other.totalCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jc(_$hash, totalCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UnnamedClustersResponse')
          ..add('items', items)
          ..add('nextCursor', nextCursor)
          ..add('totalCount', totalCount))
        .toString();
  }
}

class UnnamedClustersResponseBuilder
    implements
        Builder<UnnamedClustersResponse, UnnamedClustersResponseBuilder> {
  _$UnnamedClustersResponse? _$v;

  ListBuilder<UnnamedClusterSummary>? _items;
  ListBuilder<UnnamedClusterSummary> get items =>
      _$this._items ??= ListBuilder<UnnamedClusterSummary>();
  set items(ListBuilder<UnnamedClusterSummary>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  int? _totalCount;
  int? get totalCount => _$this._totalCount;
  set totalCount(int? totalCount) => _$this._totalCount = totalCount;

  UnnamedClustersResponseBuilder() {
    UnnamedClustersResponse._defaults(this);
  }

  UnnamedClustersResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _totalCount = $v.totalCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UnnamedClustersResponse other) {
    _$v = other as _$UnnamedClustersResponse;
  }

  @override
  void update(void Function(UnnamedClustersResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UnnamedClustersResponse build() => _build();

  _$UnnamedClustersResponse _build() {
    _$UnnamedClustersResponse _$result;
    try {
      _$result = _$v ??
          _$UnnamedClustersResponse._(
            items: items.build(),
            nextCursor: nextCursor,
            totalCount: BuiltValueNullFieldError.checkNotNull(
                totalCount, r'UnnamedClustersResponse', 'totalCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UnnamedClustersResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
