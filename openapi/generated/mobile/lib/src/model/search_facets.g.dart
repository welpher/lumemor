// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_facets.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SearchFacets extends SearchFacets {
  @override
  final BuiltList<PersonFacetCount> people;
  @override
  final BuiltList<PlaceFacetCount> places;
  @override
  final BuiltList<YearFacetCount> years;
  @override
  final BuiltList<CameraFacetCount> cameras;
  @override
  final BuiltList<KindFacetCount> kinds;
  @override
  final BuiltList<AlbumFacetCount> albums;
  @override
  final BuiltList<TagFacetCount> tags;

  factory _$SearchFacets([void Function(SearchFacetsBuilder)? updates]) =>
      (SearchFacetsBuilder()..update(updates))._build();

  _$SearchFacets._(
      {required this.people,
      required this.places,
      required this.years,
      required this.cameras,
      required this.kinds,
      required this.albums,
      required this.tags})
      : super._();
  @override
  SearchFacets rebuild(void Function(SearchFacetsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SearchFacetsBuilder toBuilder() => SearchFacetsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SearchFacets &&
        people == other.people &&
        places == other.places &&
        years == other.years &&
        cameras == other.cameras &&
        kinds == other.kinds &&
        albums == other.albums &&
        tags == other.tags;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, people.hashCode);
    _$hash = $jc(_$hash, places.hashCode);
    _$hash = $jc(_$hash, years.hashCode);
    _$hash = $jc(_$hash, cameras.hashCode);
    _$hash = $jc(_$hash, kinds.hashCode);
    _$hash = $jc(_$hash, albums.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SearchFacets')
          ..add('people', people)
          ..add('places', places)
          ..add('years', years)
          ..add('cameras', cameras)
          ..add('kinds', kinds)
          ..add('albums', albums)
          ..add('tags', tags))
        .toString();
  }
}

class SearchFacetsBuilder
    implements Builder<SearchFacets, SearchFacetsBuilder> {
  _$SearchFacets? _$v;

  ListBuilder<PersonFacetCount>? _people;
  ListBuilder<PersonFacetCount> get people =>
      _$this._people ??= ListBuilder<PersonFacetCount>();
  set people(ListBuilder<PersonFacetCount>? people) => _$this._people = people;

  ListBuilder<PlaceFacetCount>? _places;
  ListBuilder<PlaceFacetCount> get places =>
      _$this._places ??= ListBuilder<PlaceFacetCount>();
  set places(ListBuilder<PlaceFacetCount>? places) => _$this._places = places;

  ListBuilder<YearFacetCount>? _years;
  ListBuilder<YearFacetCount> get years =>
      _$this._years ??= ListBuilder<YearFacetCount>();
  set years(ListBuilder<YearFacetCount>? years) => _$this._years = years;

  ListBuilder<CameraFacetCount>? _cameras;
  ListBuilder<CameraFacetCount> get cameras =>
      _$this._cameras ??= ListBuilder<CameraFacetCount>();
  set cameras(ListBuilder<CameraFacetCount>? cameras) =>
      _$this._cameras = cameras;

  ListBuilder<KindFacetCount>? _kinds;
  ListBuilder<KindFacetCount> get kinds =>
      _$this._kinds ??= ListBuilder<KindFacetCount>();
  set kinds(ListBuilder<KindFacetCount>? kinds) => _$this._kinds = kinds;

  ListBuilder<AlbumFacetCount>? _albums;
  ListBuilder<AlbumFacetCount> get albums =>
      _$this._albums ??= ListBuilder<AlbumFacetCount>();
  set albums(ListBuilder<AlbumFacetCount>? albums) => _$this._albums = albums;

  ListBuilder<TagFacetCount>? _tags;
  ListBuilder<TagFacetCount> get tags =>
      _$this._tags ??= ListBuilder<TagFacetCount>();
  set tags(ListBuilder<TagFacetCount>? tags) => _$this._tags = tags;

  SearchFacetsBuilder() {
    SearchFacets._defaults(this);
  }

  SearchFacetsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _people = $v.people.toBuilder();
      _places = $v.places.toBuilder();
      _years = $v.years.toBuilder();
      _cameras = $v.cameras.toBuilder();
      _kinds = $v.kinds.toBuilder();
      _albums = $v.albums.toBuilder();
      _tags = $v.tags.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SearchFacets other) {
    _$v = other as _$SearchFacets;
  }

  @override
  void update(void Function(SearchFacetsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SearchFacets build() => _build();

  _$SearchFacets _build() {
    _$SearchFacets _$result;
    try {
      _$result = _$v ??
          _$SearchFacets._(
            people: people.build(),
            places: places.build(),
            years: years.build(),
            cameras: cameras.build(),
            kinds: kinds.build(),
            albums: albums.build(),
            tags: tags.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'people';
        people.build();
        _$failedField = 'places';
        places.build();
        _$failedField = 'years';
        years.build();
        _$failedField = 'cameras';
        cameras.build();
        _$failedField = 'kinds';
        kinds.build();
        _$failedField = 'albums';
        albums.build();
        _$failedField = 'tags';
        tags.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SearchFacets', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
