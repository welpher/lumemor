import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/repository/people_models.dart';

NamedPerson person(String id, String name, {int photos = 1}) =>
    NamedPerson(clusterId: id, name: name, photoCount: photos);

void main() {
  group('yearSpanLabel', () {
    test('an empty cluster has no span', () {
      expect(yearSpanLabel(const <DateTime>[]), isNull);
    });

    test('one year reads alone', () {
      expect(yearSpanLabel([DateTime(2024, 3, 1)]), '2024');
      expect(
        yearSpanLabel([DateTime(2024, 3, 1), DateTime(2024, 11, 30)]),
        '2024',
      );
    });

    test('several years read as the lowest-to-highest span', () {
      expect(
        yearSpanLabel([
          DateTime(2025, 5, 2),
          DateTime(2023, 8, 14),
          DateTime(2024, 12, 25),
        ]),
        '2023\u20132025',
      );
    });
  });

  group('namingIntentFor', () {
    final people = [
      person('c-ada', 'Ada'),
      person('c-grace', 'Grace'),
      person('c-ada-2', 'Ada'),
    ];

    test('an empty or blank name has no intent (save stays disabled)', () {
      expect(namingIntentFor('', people), isNull);
      expect(namingIntentFor('   ', people), isNull);
    });

    test('a fresh name creates a person, trimmed', () {
      final intent = namingIntentFor('  Mom ', people);
      expect(intent, isA<CreatePersonIntent>());
      expect((intent as CreatePersonIntent).name, 'Mom');
    });

    test('an existing name merges into that person, never a duplicate', () {
      final intent = namingIntentFor('Grace', people);
      expect(intent, isA<MergeIntoPersonIntent>());
      expect((intent as MergeIntoPersonIntent).person.clusterId, 'c-grace');
    });

    test('the match is trimmed and case-insensitive', () {
      final intent = namingIntentFor('  grace  ', people);
      expect(intent, isA<MergeIntoPersonIntent>());
      expect((intent as MergeIntoPersonIntent).person.clusterId, 'c-grace');
    });

    test('duplicate names resolve to the first person the server listed', () {
      final intent = namingIntentFor('ada', people);
      expect((intent as MergeIntoPersonIntent).person.clusterId, 'c-ada');
    });
  });

  test('a cluster detail reports the span of its faces\' years', () {
    final detail = ClusterDetail(
      clusterId: 'c-1',
      photoCount: 3,
      faces: [
        ClusterFace(id: 'f-1', takenAt: DateTime(2024, 2, 2)),
        ClusterFace(id: 'f-2', takenAt: DateTime(2026, 9, 9)),
      ],
    );
    expect(detail.yearSpan, '2024\u20132026');
    expect(detail.label, isNull);
  });
}
