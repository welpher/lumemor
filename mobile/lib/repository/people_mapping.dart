import 'people_models.dart';

/// The contract-to-model mapping of the people surface, kept pure so the
/// shapes are unit-tested without HTTP.
///
/// Every parser takes the decoded JSON body and a URL resolver (the session's
/// `absolute`): the contract's `thumbnail` fields are PATHS on the instance
/// ("/api/v1/faces/.../thumbnail"), never absolute URLs, and the app attaches
/// its own origin. A body that does not match the contract throws
/// [FormatException]; the caller maps that onto the generic error face rather
/// than rendering half a person.

typedef UrlResolver = String Function(String path);

/// The named people (`GET /people`): an array of `PersonSummary`.
List<NamedPerson> namedPeopleFromJson(
  Object? body, {
  required UrlResolver absoluteUrl,
}) {
  if (body is! List) {
    throw const FormatException('people must be an array');
  }
  return [
    for (final entry in body)
      NamedPerson(
        clusterId: _string(entry, 'clusterId'),
        name: _string(entry, 'name'),
        photoCount: _count(entry, 'photoCount'),
        thumbnailUrl: _thumbnail(entry, absoluteUrl),
      ),
  ];
}

/// One unnamed page (`GET /people/unnamed`): `items`, `totalCount` and an
/// optional `nextCursor`.
UnnamedPage unnamedPageFromJson(
  Object? body, {
  required UrlResolver absoluteUrl,
}) {
  final items = _list(body, 'items');
  return UnnamedPage(
    items: [
      for (final entry in items)
        UnnamedCluster(
          clusterId: _string(entry, 'clusterId'),
          faceCount: _count(entry, 'faceCount'),
          thumbnailUrl: _thumbnail(entry, absoluteUrl),
        ),
    ],
    totalCount: _count(body, 'totalCount'),
    nextCursor: _map(body)['nextCursor'] is String
        ? _map(body)['nextCursor'] as String
        : null,
  );
}

/// One cluster's detail (`GET /people/{clusterId}`).
ClusterDetail clusterDetailFromJson(
  Object? body, {
  required UrlResolver absoluteUrl,
}) {
  final label = _map(body)['label'];
  if (label != null && label is! Map) {
    throw const FormatException('label must be an object or null');
  }
  return ClusterDetail(
    clusterId: _string(body, 'clusterId'),
    label: label == null ? null : _string(label, 'name'),
    photoCount: _count(body, 'photoCount'),
    faces: [
      for (final entry in _list(body, 'faces'))
        ClusterFace(
          id: _string(entry, 'id'),
          takenAt: _dateTime(entry),
          thumbnailUrl: _thumbnail(entry, absoluteUrl),
        ),
    ],
  );
}

/// The unnamed region's whole listing: the pages are walked until the cursor
/// runs out. The wire's page size (default 60) stays the server's call; the
/// page cap keeps one runaway response chain from holding the sheet open.
Future<UnnamedPage> collectUnnamedPages(
  Future<UnnamedPage> Function(String? cursor) fetch, {
  int maxPages = 10,
}) async {
  final items = <UnnamedCluster>[];
  var totalCount = 0;
  String? cursor;
  for (var page = 0; page < maxPages; page++) {
    final result = await fetch(cursor);
    items.addAll(result.items);
    totalCount = result.totalCount;
    final next = result.nextCursor;
    if (next == null) break;
    cursor = next;
  }
  return UnnamedPage(items: List.unmodifiable(items), totalCount: totalCount);
}

Map<String, dynamic> _map(Object? value) {
  if (value is! Map) {
    throw const FormatException('expected an object');
  }
  return value.cast<String, dynamic>();
}

List<Object?> _list(Object? body, String field) {
  final value = _map(body)[field];
  if (value is! List) {
    throw FormatException('$field must be an array');
  }
  return value;
}

String _string(Object? body, String field) {
  final value = _map(body)[field];
  if (value is! String) {
    throw FormatException('$field must be a string');
  }
  return value;
}

int _count(Object? body, String field) {
  final value = _map(body)[field];
  if (value is! int || value < 0) {
    throw FormatException('$field must be a count');
  }
  return value;
}

DateTime _dateTime(Object? face) {
  final asset = _map(_map(face)['asset']);
  final value = asset['takenAt'];
  if (value is! String) {
    throw const FormatException('asset.takenAt must be a timestamp');
  }
  return DateTime.parse(value);
}

/// The face crop path, resolved against the instance. An absent path is the
/// honest "no crop" (the gradient stand-in), not a malformed body.
String? _thumbnail(Object? body, UrlResolver absoluteUrl) {
  final value = _map(body)['thumbnail'];
  return value is String && value.isNotEmpty ? absoluteUrl(value) : null;
}
