// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_path_completions_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumPathCompletionsResponse extends AlbumPathCompletionsResponse {
  @override
  final BuiltList<AlbumPathCompletion> completions;

  factory _$AlbumPathCompletionsResponse(
          [void Function(AlbumPathCompletionsResponseBuilder)? updates]) =>
      (AlbumPathCompletionsResponseBuilder()..update(updates))._build();

  _$AlbumPathCompletionsResponse._({required this.completions}) : super._();
  @override
  AlbumPathCompletionsResponse rebuild(
          void Function(AlbumPathCompletionsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumPathCompletionsResponseBuilder toBuilder() =>
      AlbumPathCompletionsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumPathCompletionsResponse &&
        completions == other.completions;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, completions.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumPathCompletionsResponse')
          ..add('completions', completions))
        .toString();
  }
}

class AlbumPathCompletionsResponseBuilder
    implements
        Builder<AlbumPathCompletionsResponse,
            AlbumPathCompletionsResponseBuilder> {
  _$AlbumPathCompletionsResponse? _$v;

  ListBuilder<AlbumPathCompletion>? _completions;
  ListBuilder<AlbumPathCompletion> get completions =>
      _$this._completions ??= ListBuilder<AlbumPathCompletion>();
  set completions(ListBuilder<AlbumPathCompletion>? completions) =>
      _$this._completions = completions;

  AlbumPathCompletionsResponseBuilder() {
    AlbumPathCompletionsResponse._defaults(this);
  }

  AlbumPathCompletionsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _completions = $v.completions.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumPathCompletionsResponse other) {
    _$v = other as _$AlbumPathCompletionsResponse;
  }

  @override
  void update(void Function(AlbumPathCompletionsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumPathCompletionsResponse build() => _build();

  _$AlbumPathCompletionsResponse _build() {
    _$AlbumPathCompletionsResponse _$result;
    try {
      _$result = _$v ??
          _$AlbumPathCompletionsResponse._(
            completions: completions.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'completions';
        completions.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumPathCompletionsResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
