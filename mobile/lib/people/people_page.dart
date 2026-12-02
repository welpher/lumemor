import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/people_models.dart';
import '../repository/people_repository.dart';
import '../shell/adaptive.dart';
import '../shell/state_view.dart';
import '../shell/toast.dart';
import '../shell/top_bar.dart';
import '../shell/two_pane.dart';
import 'face_avatar.dart';
import 'naming_dialog.dart';
import 'person_detail_page.dart';
import 'unnamed_sheet.dart';

/// The people tab (§7.6): the unnamed entry when anything is waiting for a
/// name, then the named people as 92px circles -- a circle is a person, a
/// square is a photo. An unnamed cluster is NOT another cell: it lives behind
/// the one entry, which opens the group sheet.
///
/// From 1024 up the same people and the same detail become two panes
/// (§7.17): the names on the left, the chosen person's wall on the right. The
/// unnamed entry stays one row at the top of the list -- still one entry, not
/// a cell.
class LumemorPeoplePage extends ConsumerStatefulWidget {
  const LumemorPeoplePage({super.key});

  @override
  ConsumerState<LumemorPeoplePage> createState() => _LumemorPeoplePageState();
}

class _LumemorPeoplePageState extends ConsumerState<LumemorPeoplePage> {
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<bool> _collapsed = ValueNotifier(false);

  /// The person the right pane is showing. Kept across tab switches, so the
  /// tab returns to the person who was open.
  String? _selectedClusterId;

  @override
  void dispose() {
    _scroll.dispose();
    _collapsed.dispose();
    super.dispose();
  }

  void _openPerson(NamedPerson person) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LumemorPersonDetailPage(person: person),
      ),
    );
  }

  /// The unnamed list, then -- if a group was tapped -- the naming layer over
  /// this same page (§7.19). The list closes first: the layer is the second
  /// step of one task, not a page stacked on a sheet.
  Future<void> _openUnnamed() async {
    final cluster = await showUnnamedPeopleSheet(context);
    if (!mounted || cluster == null) return;
    final message = await showNamingDialog(context, cluster: cluster);
    if (!mounted || message == null) return;
    showLumemorToast(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final named = ref.watch(namedPeopleProvider);
    final unnamed = ref.watch(unnamedPeopleProvider);
    final people = named.value ?? const <NamedPerson>[];
    final unnamedCount = unnamed.value?.totalCount ?? 0;
    final loading =
        (named.isLoading && !named.hasValue) ||
        (unnamed.isLoading && !unnamed.hasValue);
    final failed =
        (named.hasError && !named.hasValue) ||
        (unnamed.hasError && !unnamed.hasValue);
    final headers = ref.watch(thumbnailHeadersProvider);
    final layout = LumemorLayout.of(context);

    final body = layout.isWide
        ? _panes(
            context: context,
            people: people,
            headers: headers,
            unnamedCount: unnamedCount,
            loading: loading,
            failed: failed,
          )
        : _stacked(
            context: context,
            people: people,
            headers: headers,
            unnamedCount: unnamedCount,
            loading: loading,
            failed: failed,
          );

    return Column(
      children: [
        if (!layout.isTablet)
          ValueListenableBuilder<bool>(
            valueListenable: _collapsed,
            builder: (context, collapsed, child) => LumemorTopBar(
              title: context.t('nav_people'),
              showTitle: collapsed,
            ),
          ),
        Expanded(child: body),
      ],
    );
  }

  /// ≥1024: the names and the chosen person's wall side by side.
  Widget _panes({
    required BuildContext context,
    required List<NamedPerson> people,
    required Map<String, String> headers,
    required int unnamedCount,
    required bool loading,
    required bool failed,
  }) {
    if (loading || failed || (people.isEmpty && unnamedCount == 0)) {
      return _state(context, loading: loading, failed: failed);
    }

    NamedPerson? selected;
    for (final person in people) {
      if (person.clusterId == _selectedClusterId) selected = person;
    }

    return PopScope(
      // The pane is not a pushed route: the system back hands the detail
      // back to the list (the phone's back pops to the same place), and only
      // an empty selection leaves the tab (§7.17: the back behaviour does
      // not change with the container).
      canPop: _selectedClusterId == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() => _selectedClusterId = null);
      },
      child: LumemorTwoPane(
        list: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LumemorPaneHeader(title: context.t('nav_people')),
            Expanded(
              child: ListView(
                children: [
                  if (unnamedCount > 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                      child: _UnnamedEntry(
                        count: unnamedCount,
                        onTap: _openUnnamed,
                      ),
                    ),
                  for (final person in people)
                    LumemorPaneRow(
                      leading: LumemorFaceAvatar(
                        seed: person.clusterId,
                        imageHeaders: headers,
                        url: person.thumbnailUrl,
                        size: LumemorMetrics.rowAvatar,
                      ),
                      title: person.name,
                      meta: context.t('people_photo_count', {
                        'count': person.photoCount,
                      }),
                      selected: person.clusterId == _selectedClusterId,
                      onTap: () =>
                          setState(() => _selectedClusterId = person.clusterId),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
        detail: selected == null
            ? null
            : LumemorPersonDetailPage(
                key: ValueKey(selected.clusterId),
                person: selected,
                pane: true,
              ),
      ),
    );
  }

  Widget _stacked({
    required BuildContext context,
    required List<NamedPerson> people,
    required Map<String, String> headers,
    required int unnamedCount,
    required bool loading,
    required bool failed,
  }) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) {
          _collapsed.value =
              notification.metrics.pixels > LumemorMetrics.collapseThreshold;
        }
        return false;
      },
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverToBoxAdapter(
            child: LumemorLargeTitle(title: context.t('nav_people')),
          ),
          if (loading || failed || (people.isEmpty && unnamedCount == 0))
            SliverFillRemaining(
              hasScrollBody: false,
              child: _state(context, loading: loading, failed: failed),
            )
          else ...[
            if (unnamedCount > 0)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: _UnnamedEntry(
                    count: unnamedCount,
                    onTap: _openUnnamed,
                  ),
                ),
              ),
            if (people.isNotEmpty)
              SliverLayoutBuilder(
                builder: (context, constraints) {
                  final columns = math.max(
                    3,
                    (constraints.crossAxisExtent /
                            LumemorMetrics.peopleGridMinExtent)
                        .floor(),
                  );
                  const inset = 12.0;
                  final cellWidth =
                      (constraints.crossAxisExtent -
                          inset * 2 -
                          LumemorMetrics.peopleGridGap * (columns - 1)) /
                      columns;
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: inset),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: LumemorMetrics.peopleGridGap,
                        childAspectRatio:
                            cellWidth / LumemorMetrics.peopleCellHeight,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final person = people[index];
                        return _PersonCell(
                          person: person,
                          imageHeaders: headers,
                          onTap: () => _openPerson(person),
                        );
                      }, childCount: people.length),
                    ),
                  );
                },
              ),
            const SliverToBoxAdapter(
              child: SizedBox(height: LumemorMetrics.contentBottomSpace),
            ),
          ],
        ],
      ),
    );
  }

  /// The tab's three faces, shared by both containers: one set of words.
  Widget _state(
    BuildContext context, {
    required bool loading,
    required bool failed,
  }) {
    if (loading) {
      return LumemorStateView.loading(body: context.t('people_loading'));
    }
    if (failed) {
      return LumemorStateView.error(
        body: context.t('internal'),
        action: TextButton(
          onPressed: () {
            ref.invalidate(namedPeopleProvider);
            ref.invalidate(unnamedPeopleProvider);
          },
          child: Text(context.t('action_retry')),
        ),
      );
    }
    return LumemorStateView.empty(
      icon: Icons.people_outline,
      title: context.t('people_empty_title'),
      body: context.t('people_empty'),
    );
  }
}

/// The unnamed entry: one row, the whole width, never a cell in the grid.
class _UnnamedEntry extends StatelessWidget {
  const _UnnamedEntry({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      child: Material(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(LumemorRadii.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.card,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.people_outline,
                    size: 20,
                    color: colors.accentSoftText,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.t('mobile_unnamed_entry', {'n': count}),
                        style: LumemorType.barAction.copyWith(
                          color: colors.accentSoftText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.t('mobile_unnamed_hint'),
                        style: LumemorType.caption.copyWith(
                          color: colors.accentSoftText.withValues(alpha: .75),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: colors.accentSoftText.withValues(alpha: .7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One named person: the circle, the name, the photo count.
class _PersonCell extends StatelessWidget {
  const _PersonCell({
    required this.person,
    required this.imageHeaders,
    required this.onTap,
  });

  final NamedPerson person;
  final Map<String, String> imageHeaders;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label:
          '${person.name} · ${context.t('people_photo_count', {'count': person.photoCount})}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LumemorRadii.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LumemorFaceAvatar(
                seed: person.clusterId,
                imageHeaders: imageHeaders,
                url: person.thumbnailUrl,
              ),
              const SizedBox(height: 6),
              Text(
                person.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: LumemorType.bodyFamily,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                context.t('people_photo_count', {'count': person.photoCount}),
                maxLines: 1,
                style: TextStyle(
                  fontFamily: LumemorType.bodyFamily,
                  fontSize: 11,
                  color: colors.textFaint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
