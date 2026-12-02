import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/people/naming_dialog.dart';
import 'package:lumemor/people/person_detail_page.dart';
import 'package:lumemor/people/people_page.dart';
import 'package:lumemor/repository/people_models.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:lumemor/shell/top_bar.dart';
import 'package:lumemor/timeline/photo_tile.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_people_repository.dart';
import 'support/harness.dart';

Future<void> _openPeopleTab(WidgetTester tester) => openTab(tester, 'People');

Future<void> _openUnnamedSheet(WidgetTester tester) async {
  await _openPeopleTab(tester);
  await tester.tap(find.text('4 more people to name'));
  await tester.pumpAndSettle();
}

Future<void> _openNamingDialog(WidgetTester tester) async {
  await _openUnnamedSheet(tester);
  await tester.tap(find.text('6 photos'));
  await tester.pumpAndSettle();
}

TextButton _saveButton(WidgetTester tester) =>
    tester.widget<TextButton>(find.widgetWithText(TextButton, 'Save'));

void main() {
  testWidgets('the people tab shows named people and the unnamed entry', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openPeopleTab(tester);

    expect(find.byType(LumemorPeoplePage), findsOneWidget);
    for (final name in ['Ada', 'Grace', 'Mom', 'Dad', 'Uncle', 'Grandma']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('128 photos'), findsOneWidget);
    expect(find.text('4 more people to name'), findsOneWidget);
    // The unnamed region is an entry, never a seventh cell: the grid holds
    // exactly the named people.
    expect(find.text('6 photos'), findsNothing);
  });

  testWidgets('the unnamed entry opens the group sheet with counts and years', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openUnnamedSheet(tester);

    expect(find.text('Unnamed people'), findsOneWidget);
    expect(find.text('4 groups'), findsOneWidget);
    expect(find.text('6 photos'), findsOneWidget);
    expect(find.text('Most often in 2023\u20132025'), findsOneWidget);
    expect(find.text('11 photos'), findsOneWidget);
    expect(find.text('Most often in 2024'), findsOneWidget);
    expect(find.text('This group is gone'), findsNothing);
  });

  testWidgets('an empty people list shows the empty state', (tester) async {
    await pumpLumemor(
      tester,
      people: FakePeopleRepository(named: const [], unnamed: const []),
    );
    await _openPeopleTab(tester);

    expect(find.text('No people yet'), findsOneWidget);
    expect(find.text('Photos with faces will show up here.'), findsOneWidget);
  });

  testWidgets('the naming dialog is a tall sheet over the people page', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openNamingDialog(tester);

    expect(find.byType(LumemorNamingDialog), findsOneWidget);
    expect(find.text('Name this group'), findsOneWidget);
    expect(
      find.text('6 photos · most often in 2023\u20132025'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Tap an existing person to merge; type a new name to create one.',
      ),
      findsOneWidget,
    );
    expect(_saveButton(tester).onPressed, isNull);

    // §7.19: a layer over the page, never a page of its own -- the people tab
    // (its entry and its grid) stays mounted and dimmed behind it, and the
    // layer covers at most 92% of the screen.
    expect(find.byType(LumemorPeoplePage), findsOneWidget);
    expect(find.text('4 more people to name'), findsOneWidget);
    expect(find.text('Ada'), findsWidgets);
    expect(
      tester.getSize(find.byType(LumemorNamingDialog)).height,
      lessThanOrEqualTo(referenceSize.height * 0.92),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.autofocus, isTrue);
    final editable = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(TextField),
        matching: find.byType(EditableText),
      ),
    );
    expect(editable.focusNode.hasFocus, isTrue);
  });

  testWidgets('a fresh name saves a new person and echoes it', (tester) async {
    final repository = samplePeopleRepository();
    await pumpLumemor(tester, people: repository);
    await _openNamingDialog(tester);

    await tester.enterText(find.byType(TextField), 'Nora');
    await tester.pumpAndSettle();
    expect(find.textContaining('already exists'), findsNothing);
    expect(_saveButton(tester).onPressed, isNotNull);

    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.calls, contains('label:u-1:Nora'));
    expect(find.text('Named \u201cNora\u201d'), findsOneWidget);
    expect(find.byType(LumemorNamingDialog), findsNothing);
    // The group left the unnamed region and the new person joined the grid
    // behind the layer.
    expect(find.text('3 more people to name'), findsOneWidget);
    expect(find.text('Nora'), findsOneWidget);
  });

  testWidgets('an existing name warns before saving and merges', (
    tester,
  ) async {
    final repository = samplePeopleRepository();
    await pumpLumemor(tester, people: repository);
    await _openNamingDialog(tester);

    await tester.enterText(find.byType(TextField), 'Grace');
    await tester.pumpAndSettle();
    expect(
      find.text('\u201cGrace\u201d already exists \u2014 saving will merge.'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.calls, contains('merge:u-1:p-grace'));
    expect(repository.calls, isNot(contains('label:u-1:Grace')));
    expect(find.text('Merged into \u201cGrace\u201d'), findsOneWidget);
    expect(find.byType(LumemorNamingDialog), findsNothing);
  });

  testWidgets('tapping an existing person fills the field and shows the hint', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openNamingDialog(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(LumemorNamingDialog),
        matching: find.text('Grace'),
      ),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Grace');
    expect(
      find.text('\u201cGrace\u201d already exists \u2014 saving will merge.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed save keeps the dialog with an inline retry', (
    tester,
  ) async {
    final repository = samplePeopleRepository()
      ..writeError = Exception('offline');
    await pumpLumemor(tester, people: repository);
    await _openNamingDialog(tester);

    await tester.enterText(find.byType(TextField), 'Nora');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.byType(LumemorNamingDialog), findsOneWidget);
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);

    repository.writeError = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(repository.calls.last, 'label:u-1:Nora');
    expect(find.byType(LumemorNamingDialog), findsNothing);
  });

  testWidgets('a group someone else handled closes the dialog with a toast', (
    tester,
  ) async {
    final repository = samplePeopleRepository();
    await pumpLumemor(tester, people: repository);
    await _openNamingDialog(tester);

    repository.gone.add('u-1');
    await tester.enterText(find.byType(TextField), 'Nora');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.byType(LumemorNamingDialog), findsNothing);
    expect(find.text('This group is gone'), findsOneWidget);
  });

  testWidgets('a group already gone closes on entry with a toast', (
    tester,
  ) async {
    final repository = samplePeopleRepository();
    repository.details.remove('u-1');
    await pumpLumemor(tester, people: repository);
    await _openUnnamedSheet(tester);

    // The list still names the group (its own face count), but the detail is
    // the contract's 404: the dialog must not open onto a dead group.
    await tester.tap(find.text('8 faces'));
    await tester.pumpAndSettle();

    expect(find.byType(LumemorNamingDialog), findsNothing);
    expect(find.text('This group is gone'), findsOneWidget);
  });

  testWidgets('saving shows the saving state until the write lands', (
    tester,
  ) async {
    final repository = samplePeopleRepository();
    final hold = Completer<void>();
    repository.holdWrites = hold;
    await pumpLumemor(tester, people: repository);
    await _openNamingDialog(tester);

    await tester.enterText(find.byType(TextField), 'Nora');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pump();

    expect(find.text('Saving\u2026'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Saving\u2026'))
          .onPressed,
      isNull,
    );

    hold.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LumemorNamingDialog), findsNothing);
    expect(find.text('Named \u201cNora\u201d'), findsOneWidget);
  });

  testWidgets('the naming dialog becomes a 480-wide card from 600 up', (
    tester,
  ) async {
    await pumpLumemor(tester);
    tester.view.physicalSize = const Size(834, 1194);
    await tester.pumpAndSettle();
    await _openNamingDialog(tester);

    final card = find.byKey(const ValueKey('naming-card'));
    expect(card, findsOneWidget);
    expect(tester.getSize(card).width, 480);
    // The card's header replaces the phone's glass top bar.
    expect(
      find.descendant(of: card, matching: find.byType(LumemorTopBar)),
      findsNothing,
    );
    expect(find.widgetWithText(TextButton, 'Save'), findsOneWidget);
  });

  testWidgets(
    'the person detail is a read-only wall with no rename or avatar',
    (tester) async {
      await pumpLumemor(tester);
      await _openPeopleTab(tester);

      await tester.tap(find.text('Ada'));
      await tester.pumpAndSettle();

      expect(find.byType(LumemorPersonDetailPage), findsOneWidget);
      expect(find.text('Ada'), findsWidgets);
      expect(find.text('128 photos'), findsOneWidget);
      expect(find.byType(LumemorPhotoTile), findsNWidgets(4));

      // §7.18: a named person is read-only on the phone.
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);
      expect(find.text('Rename'), findsNothing);
      expect(find.byType(LumemorIconButton), findsOneWidget);
      expect(find.byType(LumemorCapsule), findsNothing);
    },
  );

  testWidgets('a person with no photos shows the empty wall', (tester) async {
    await pumpLumemor(
      tester,
      people: FakePeopleRepository(
        named: const [
          NamedPerson(clusterId: 'p-1', name: 'Ada', photoCount: 3),
        ],
        unnamed: const [UnnamedCluster(clusterId: 'u-1', faceCount: 1)],
      ),
    );
    await _openPeopleTab(tester);
    await tester.tap(find.text('Ada'));
    await tester.pumpAndSettle();

    expect(find.text('No people yet'), findsOneWidget);
  });

  // The ≥600 card is the phone's sheet in another container: the keyboard
  // must not bury the card's footer, and the header must stay pinned while
  // the body scrolls (§7.19's cancel / title / save row). Both were true of
  // the sheet and false of the card before the adaptive review.
  testWidgets('the naming card clears the keyboard and keeps its header', (
    tester,
  ) async {
    await pumpLumemor(tester);
    tester.view.physicalSize = const Size(834, 1194);
    await tester.pumpAndSettle();
    await _openNamingDialog(tester);

    // The keyboard arrives: 320 of the screen's bottom.
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('naming-card'));
    final cardRect = tester.getRect(card);
    expect(
      cardRect.bottom,
      lessThanOrEqualTo(1194 - 320 + 0.5),
      reason: 'the card must end above the keyboard',
    );

    // The header does not scroll: drag the body and the save label stays.
    final before = tester.getRect(find.widgetWithText(TextButton, 'Save')).top;
    await tester.drag(
      find.descendant(of: card, matching: find.byType(SingleChildScrollView)),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    final after = tester.getRect(find.widgetWithText(TextButton, 'Save')).top;
    expect(after, before, reason: 'the header is pinned in both containers');
    expect(find.text('Name this group'), findsOneWidget);
  });
}
