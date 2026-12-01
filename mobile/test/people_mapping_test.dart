import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/repository/people_mapping.dart';
import 'package:lumemor/repository/people_models.dart';

String absolute(String path) => 'http://instance.test$path';

void main() {
  group('namedPeopleFromJson', () {
    test('maps the contract\'s twoPeople example', () {
      final people = namedPeopleFromJson([
        {
          'clusterId': '0192f4a1-5b6c-7d8e-9f0a-2b3c4d5e6f70',
          'name': 'Ada',
          'photoCount': 9,
          'representativeFaceId': '0192f4a1-5b6c-7d8e-9f0a-2b3c4d5e6f71',
          'thumbnail':
              '/api/v1/faces/0192f4a1-5b6c-7d8e-9f0a-2b3c4d5e6f71/thumbnail',
        },
      ], absoluteUrl: absolute);

      expect(people, hasLength(1));
      expect(people.single.clusterId, '0192f4a1-5b6c-7d8e-9f0a-2b3c4d5e6f70');
      expect(people.single.name, 'Ada');
      expect(people.single.photoCount, 9);
      expect(
        people.single.thumbnailUrl,
        'http://instance.test/api/v1/faces/0192f4a1-5b6c-7d8e-9f0a-2b3c4d5e6f71/thumbnail',
      );
    });

    test('an empty array is an empty list, not an error', () {
      expect(namedPeopleFromJson([], absoluteUrl: absolute), isEmpty);
    });

    test('a missing name is a malformed body', () {
      expect(
        () => namedPeopleFromJson([
          {'clusterId': 'c-1', 'photoCount': 1, 'thumbnail': '/x'},
        ], absoluteUrl: absolute),
        throwsFormatException,
      );
    });

    test('a negative count is a malformed body', () {
      expect(
        () => namedPeopleFromJson([
          {
            'clusterId': 'c-1',
            'name': 'Ada',
            'photoCount': -1,
            'thumbnail': '/x',
          },
        ], absoluteUrl: absolute),
        throwsFormatException,
      );
    });

    test('a body that is not an array is malformed', () {
      expect(
        () => namedPeopleFromJson({'items': []}, absoluteUrl: absolute),
        throwsFormatException,
      );
    });
  });

  group('unnamedPageFromJson', () {
    test('maps a page with a cursor and the whole count', () {
      final page = unnamedPageFromJson({
        'items': [
          {
            'clusterId': 'u-1',
            'faceCount': 8,
            'representativeFaceId': 'f-1',
            'thumbnail': '/api/v1/faces/f-1/thumbnail',
          },
          {
            'clusterId': 'u-2',
            'faceCount': 2,
            'representativeFaceId': 'f-2',
            'thumbnail': '/api/v1/faces/f-2/thumbnail',
          },
        ],
        'nextCursor': 'GJwAARBkYWQ1YTQ2',
        'totalCount': 7,
      }, absoluteUrl: absolute);

      expect(page.items.map((cluster) => cluster.clusterId), ['u-1', 'u-2']);
      expect(page.items.first.faceCount, 8);
      expect(page.nextCursor, 'GJwAARBkYWQ1YTQ2');
      expect(page.totalCount, 7);
    });

    test('the last page carries no cursor', () {
      final page = unnamedPageFromJson({
        'items': [],
        'totalCount': 0,
      }, absoluteUrl: absolute);
      expect(page.nextCursor, isNull);
      expect(page.totalCount, 0);
    });
  });

  group('clusterDetailFromJson', () {
    test('maps an unnamed cluster with its faces and their timestamps', () {
      final detail = clusterDetailFromJson({
        'clusterId': 'u-1',
        'label': null,
        'birthDate': null,
        'avatarFaceId': null,
        'photoCount': 2,
        'faces': [
          {
            'id': 'f-1',
            'assetId': 'a-1',
            'score': 0.94,
            'thumbnail': '/api/v1/faces/f-1/thumbnail',
            'asset': {
              'takenAt': '2026-10-13T12:30:00Z',
              'originalFilename': 'IMG_1234.jpg',
            },
          },
        ],
      }, absoluteUrl: absolute);

      expect(detail.clusterId, 'u-1');
      expect(detail.label, isNull);
      expect(detail.photoCount, 2);
      expect(detail.faces.single.id, 'f-1');
      expect(
        detail.faces.single.takenAt.toUtc(),
        DateTime.utc(2026, 10, 13, 12, 30),
      );
      expect(
        detail.faces.single.thumbnailUrl,
        'http://instance.test/api/v1/faces/f-1/thumbnail',
      );
    });

    test('a labeled cluster carries the caller\'s name', () {
      final detail = clusterDetailFromJson({
        'clusterId': 'c-1',
        'label': {'name': 'Ada'},
        'birthDate': null,
        'avatarFaceId': null,
        'photoCount': 0,
        'faces': [],
      }, absoluteUrl: absolute);
      expect(detail.label, 'Ada');
      expect(detail.yearSpan, isNull);
    });

    test('a face without a timestamp is malformed', () {
      expect(
        () => clusterDetailFromJson({
          'clusterId': 'c-1',
          'label': null,
          'photoCount': 1,
          'faces': [
            {'id': 'f-1', 'assetId': 'a-1', 'score': 0.9, 'asset': {}},
          ],
        }, absoluteUrl: absolute),
        throwsFormatException,
      );
    });
  });

  group('collectUnnamedPages', () {
    UnnamedPage page(
      List<UnnamedCluster> items, {
      String? next,
      int total = 0,
    }) => UnnamedPage(items: items, nextCursor: next, totalCount: total);

    test('walks every page and keeps the last whole count', () async {
      final cursors = <String?>[];
      final result = await collectUnnamedPages((cursor) async {
        cursors.add(cursor);
        if (cursor == null) {
          return page(
            [const UnnamedCluster(clusterId: 'u-1', faceCount: 8)],
            next: 'page-2',
            total: 2,
          );
        }
        return page([
          const UnnamedCluster(clusterId: 'u-2', faceCount: 2),
        ], total: 2);
      });

      expect(cursors, [null, 'page-2']);
      expect(result.items.map((cluster) => cluster.clusterId), ['u-1', 'u-2']);
      expect(result.totalCount, 2);
      expect(result.nextCursor, isNull);
    });

    test('stops at a single page when there is no cursor', () async {
      var calls = 0;
      final result = await collectUnnamedPages((cursor) async {
        calls++;
        return page([
          const UnnamedCluster(clusterId: 'u-1', faceCount: 1),
        ], total: 1);
      });
      expect(calls, 1);
      expect(result.items, hasLength(1));
    });

    test('the page cap bounds a runaway cursor chain', () async {
      var calls = 0;
      await collectUnnamedPages((cursor) async {
        calls++;
        return page(
          [const UnnamedCluster(clusterId: 'u', faceCount: 1)],
          next: 'more',
          total: 99,
        );
      }, maxPages: 3);
      expect(calls, 3);
    });
  });
}
