// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumCreateRequest extends AlbumCreateRequest {
  @override
  final String title;
  @override
  final String rootPath;
  @override
  final bool? allowAppWrites;
  @override
  final bool? inTimeline;
  @override
  final BuiltList<String>? audience;

  factory _$AlbumCreateRequest(
          [void Function(AlbumCreateRequestBuilder)? updates]) =>
      (AlbumCreateRequestBuilder()..update(updates))._build();

  _$AlbumCreateRequest._(
      {required this.title,
      required this.rootPath,
      this.allowAppWrites,
      this.inTimeline,
      this.audience})
      : super._();
  @override
  AlbumCreateRequest rebuild(
          void Function(AlbumCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumCreateRequestBuilder toBuilder() =>
      AlbumCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumCreateRequest &&
        title == other.title &&
        rootPath == other.rootPath &&
        allowAppWrites == other.allowAppWrites &&
        inTimeline == other.inTimeline &&
        audience == other.audience;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, rootPath.hashCode);
    _$hash = $jc(_$hash, allowAppWrites.hashCode);
    _$hash = $jc(_$hash, inTimeline.hashCode);
    _$hash = $jc(_$hash, audience.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumCreateRequest')
          ..add('title', title)
          ..add('rootPath', rootPath)
          ..add('allowAppWrites', allowAppWrites)
          ..add('inTimeline', inTimeline)
          ..add('audience', audience))
        .toString();
  }
}

class AlbumCreateRequestBuilder
    implements Builder<AlbumCreateRequest, AlbumCreateRequestBuilder> {
  _$AlbumCreateRequest? _$v;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _rootPath;
  String? get rootPath => _$this._rootPath;
  set rootPath(String? rootPath) => _$this._rootPath = rootPath;

  bool? _allowAppWrites;
  bool? get allowAppWrites => _$this._allowAppWrites;
  set allowAppWrites(bool? allowAppWrites) =>
      _$this._allowAppWrites = allowAppWrites;

  bool? _inTimeline;
  bool? get inTimeline => _$this._inTimeline;
  set inTimeline(bool? inTimeline) => _$this._inTimeline = inTimeline;

  ListBuilder<String>? _audience;
  ListBuilder<String> get audience =>
      _$this._audience ??= ListBuilder<String>();
  set audience(ListBuilder<String>? audience) => _$this._audience = audience;

  AlbumCreateRequestBuilder() {
    AlbumCreateRequest._defaults(this);
  }

  AlbumCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _title = $v.title;
      _rootPath = $v.rootPath;
      _allowAppWrites = $v.allowAppWrites;
      _inTimeline = $v.inTimeline;
      _audience = $v.audience?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumCreateRequest other) {
    _$v = other as _$AlbumCreateRequest;
  }

  @override
  void update(void Function(AlbumCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumCreateRequest build() => _build();

  _$AlbumCreateRequest _build() {
    _$AlbumCreateRequest _$result;
    try {
      _$result = _$v ??
          _$AlbumCreateRequest._(
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'AlbumCreateRequest', 'title'),
            rootPath: BuiltValueNullFieldError.checkNotNull(
                rootPath, r'AlbumCreateRequest', 'rootPath'),
            allowAppWrites: allowAppWrites,
            inTimeline: inTimeline,
            audience: _audience?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'audience';
        _audience?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumCreateRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
