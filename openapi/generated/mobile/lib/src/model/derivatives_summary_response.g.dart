// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'derivatives_summary_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DerivativesSummaryResponse extends DerivativesSummaryResponse {
  @override
  final int imageCount;
  @override
  final int estimateMinutes;

  factory _$DerivativesSummaryResponse(
          [void Function(DerivativesSummaryResponseBuilder)? updates]) =>
      (DerivativesSummaryResponseBuilder()..update(updates))._build();

  _$DerivativesSummaryResponse._(
      {required this.imageCount, required this.estimateMinutes})
      : super._();
  @override
  DerivativesSummaryResponse rebuild(
          void Function(DerivativesSummaryResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DerivativesSummaryResponseBuilder toBuilder() =>
      DerivativesSummaryResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DerivativesSummaryResponse &&
        imageCount == other.imageCount &&
        estimateMinutes == other.estimateMinutes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, imageCount.hashCode);
    _$hash = $jc(_$hash, estimateMinutes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DerivativesSummaryResponse')
          ..add('imageCount', imageCount)
          ..add('estimateMinutes', estimateMinutes))
        .toString();
  }
}

class DerivativesSummaryResponseBuilder
    implements
        Builder<DerivativesSummaryResponse, DerivativesSummaryResponseBuilder> {
  _$DerivativesSummaryResponse? _$v;

  int? _imageCount;
  int? get imageCount => _$this._imageCount;
  set imageCount(int? imageCount) => _$this._imageCount = imageCount;

  int? _estimateMinutes;
  int? get estimateMinutes => _$this._estimateMinutes;
  set estimateMinutes(int? estimateMinutes) =>
      _$this._estimateMinutes = estimateMinutes;

  DerivativesSummaryResponseBuilder() {
    DerivativesSummaryResponse._defaults(this);
  }

  DerivativesSummaryResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _imageCount = $v.imageCount;
      _estimateMinutes = $v.estimateMinutes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DerivativesSummaryResponse other) {
    _$v = other as _$DerivativesSummaryResponse;
  }

  @override
  void update(void Function(DerivativesSummaryResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DerivativesSummaryResponse build() => _build();

  _$DerivativesSummaryResponse _build() {
    final _$result = _$v ??
        _$DerivativesSummaryResponse._(
          imageCount: BuiltValueNullFieldError.checkNotNull(
              imageCount, r'DerivativesSummaryResponse', 'imageCount'),
          estimateMinutes: BuiltValueNullFieldError.checkNotNull(
              estimateMinutes,
              r'DerivativesSummaryResponse',
              'estimateMinutes'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
