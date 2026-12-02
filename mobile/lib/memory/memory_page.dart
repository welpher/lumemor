import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/albums_models.dart';
import '../repository/albums_repository.dart';
import '../repository/timeline_models.dart';
import '../shell/photo_wall.dart';
import '../shell/state_view.dart';
import '../shell/top_bar.dart';
import '../timeline/gradients.dart';
import '../viewer/viewer_page.dart';

/// The memory player (§7.16): a memory's photos as a reel, full screen, no
/// tabs.
///
/// A memory IS an album of type `memory`, so the photos come from the album
/// detail operation (`memoryProvider` follows its pages); the card's id is the
/// album id. Opening plays at once, one photo every four seconds, with one
/// segment of the progress bar per photo. Anything manual stops the reel where
/// it is -- a tap on either side steps and pauses, a tap in the middle pauses
/// or resumes, the grid stops it, and the app going to the background stops it
/// (the web's "manual means stop", §7.36, never a silent resume). At the last
/// photo the reel rests on it and the button becomes Play; pressing it starts
/// over from the first photo.
///
/// READ-ONLY BY DESIGN (§7.16): "all photos" is a wall whose tiles open the
/// viewer. Removing members, changing the cover, deleting and creating a
/// memory all live in the web app.
class LumemorMemoryPage extends ConsumerStatefulWidget {
  const LumemorMemoryPage({
    super.key,
    required this.memoryId,
    required this.title,
  });

  /// The memory's album id (the timeline card's id is the album id).
  final String memoryId;

  /// The memory's stored title. It is only ever rendered once the read
  /// succeeds: the cannot-open face never shows a name (§7.33).
  final String title;

  /// Pushes the player over the current route (a full-screen face has no
  /// tabs, the shell stays behind it).
  static void open(BuildContext context, MemorySummary memory) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            LumemorMemoryPage(memoryId: memory.id, title: memory.title),
      ),
    );
  }

  @override
  ConsumerState<LumemorMemoryPage> createState() => _LumemorMemoryPageState();
}

class _LumemorMemoryPageState extends ConsumerState<LumemorMemoryPage>
    with WidgetsBindingObserver {
  /// The reel's clock: a 40ms tick accumulating the CURRENT photo's elapsed
  /// time (the sample's ticker). It owns when the reel advances, and a widget
  /// test drives it with `pump` -- no test ever waits four real seconds.
  Timer? _timer;

  Duration _elapsed = Duration.zero;
  int _index = 0;
  int _total = 0;
  bool _playing = true;
  bool _started = false;
  bool _grid = false;

  /// The downward drag's distance, reset on every drag start.
  double _dragDy = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  // ---- the clock ---------------------------------------------------------

  /// Starts the reel the first time the photos arrive. Runs after the frame:
  /// a timer may not be started from inside build.
  void _maybeStart(AlbumDetailData? data) {
    if (_started || data == null || data.items.isEmpty) return;
    _started = true;
    _total = data.items.length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_grid) _runClock();
    });
  }

  /// Keeps the counter, the segments and the index honest if a later build
  /// carries a different number of photos (an invalidate/refresh path): the
  /// total follows the list and the index clamps into it, so the face never
  /// indexes past the end or prints a count the wall disagrees with.
  void _syncTotal(AlbumDetailData data) {
    final total = data.items.length;
    if (total == _total) return;
    _total = total;
    if (_index >= total) _index = total == 0 ? 0 : total - 1;
  }

  void _runClock() {
    _timer?.cancel();
    _timer = Timer.periodic(LumemorMotion.memoryTick, (_) => _tick());
  }

  void _stopClock() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    _elapsed += LumemorMotion.memoryTick;
    if (_elapsed >= LumemorMotion.memorySlide) {
      if (_index < _total - 1) {
        _elapsed = Duration.zero;
        setState(() => _index += 1);
        return;
      }
      // The reel rests on the last photo: the segment stays full and the
      // button becomes Play, which starts over.
      _elapsed = LumemorMotion.memorySlide;
      _stopClock();
      setState(() => _playing = false);
      return;
    }
    setState(() {});
  }

  void _pause() {
    _stopClock();
    if (!_playing) return;
    setState(() => _playing = false);
  }

  /// The play button's only job: start (or start over from the last photo's
  /// end) and keep the reel running.
  void _play() {
    if (_total == 0) return;
    final restart =
        _index >= _total - 1 && _elapsed >= LumemorMotion.memorySlide;
    setState(() {
      if (restart) {
        _index = 0;
        _elapsed = Duration.zero;
      }
      _playing = true;
    });
    _runClock();
  }

  void _toggle() {
    if (_playing) {
      _pause();
    } else {
      _play();
    }
  }

  /// A side tap: step, then stop there. At either end the tap still stops --
  /// a manual touch never leaves the reel running.
  void _step(int delta) {
    _stopClock();
    setState(() {
      final next = (_index + delta).clamp(0, _total - 1);
      if (next != _index) {
        _index = next;
        _elapsed = Duration.zero;
      }
      _playing = false;
    });
  }

  void _showGrid() {
    _pause();
    setState(() => _grid = true);
  }

  /// Back to playback from the grid: the reel resumes, from the photo it was
  /// resting on (§7.36's "switching back resumes the autoplay").
  void _showPlayback() {
    setState(() => _grid = false);
    _play();
  }

  void _close() => Navigator.of(context).maybePop();

  // ---- the app's lifecycle ----------------------------------------------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    // Leaving the app stops the reel where it is; coming back does not
    // silently resume it.
    _pause();
  }

  // ---- the faces ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(memoryProvider(widget.memoryId));
    final data = async.value;
    _maybeStart(data);
    if (data != null) _syncTotal(data);

    if (data != null && data.items.isEmpty) return _emptyFace();
    if (async.hasError) {
      return async.error is AlbumGoneException ? _goneFace() : _errorFace();
    }
    if (data == null) return _loadingFace();
    return _grid ? _gridFace(data) : _playerFace(data);
  }

  /// The one dark ground both playback faces share (media chrome is the
  /// viewer's: the palette's night, never a literal).
  Widget _nightScaffold(Widget child) =>
      Scaffold(backgroundColor: LumemorPalette.night, body: child);

  Widget _playerFace(AlbumDetailData data) {
    final asset = data.items[_index];
    final headers = ref.watch(thumbnailHeadersProvider);
    // The stage copy is the viewer's `view` derivative, not the tile crop.
    final previewUrl = ref.watch(sessionProvider).previewUrl(asset.id);
    final ink = context.colors.mediaInk;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return _nightScaffold(
      Column(
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: topInset + 10,
              left: LumemorMetrics.memorySegmentInset,
              right: LumemorMetrics.memorySegmentInset,
            ),
            child: _segments(ink),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
            child: Row(
              children: [
                LumemorIconButton(
                  key: const ValueKey('memory-close'),
                  icon: Icons.close_rounded,
                  semanticLabel: context.t('common_close'),
                  color: ink,
                  onPressed: _close,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LumemorType.sectionTitle.copyWith(color: ink),
                    ),
                  ),
                ),
                LumemorIconButton(
                  key: const ValueKey('memory-grid'),
                  icon: Icons.grid_view_rounded,
                  semanticLabel: context.t('mobile_memory_all'),
                  color: ink,
                  size: 21,
                  onPressed: _showGrid,
                ),
              ],
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragStart: (_) => _dragDy = 0,
              onVerticalDragUpdate: (details) =>
                  _dragDy = (_dragDy + details.delta.dy).clamp(0, 400),
              onVerticalDragEnd: (_) {
                if (_dragDy > LumemorMetrics.memoryCloseSwipe) _close();
                _dragDy = 0;
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _StagePhoto(asset: asset, url: previewUrl, headers: headers),
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: _Zone(
                          key: const ValueKey('memory-prev'),
                          label: context.t('memories_step_previous'),
                          onTap: () => _step(-1),
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: _Zone(
                          key: const ValueKey('memory-middle'),
                          label: _playing
                              ? context.t('mobile_memory_pause')
                              : context.t('mobile_memory_play'),
                          onTap: _toggle,
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child: _Zone(
                          key: const ValueKey('memory-next'),
                          label: context.t('memories_step_next'),
                          onTap: () => _step(1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(18, 10, 18, bottomInset + 16),
            child: Row(
              // The sample's own three-up: `N / total`, the button, the hint,
              // spread across the row. No Spacers: a Spacer is a flex sibling
              // and would eat the hint's share of the width.
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    '${_index + 1} / $_total',
                    key: const ValueKey('memory-counter'),
                    style: TextStyle(
                      fontFamily: LumemorType.bodyFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: ink.withValues(alpha: .65),
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('memory-toggle'),
                  onPressed: _toggle,
                  style: TextButton.styleFrom(
                    foregroundColor: ink,
                    minimumSize: const Size(44, LumemorMetrics.tapTarget),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    _playing
                        ? context.t('mobile_memory_pause')
                        : context.t('mobile_memory_play'),
                    style: const TextStyle(
                      fontFamily: LumemorType.bodyFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Flexible(
                  child: Text(
                    context.t('mobile_memory_hint'),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: LumemorType.bodyFamily,
                      fontSize: 12,
                      color: ink.withValues(alpha: .65),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _segments(Color ink) => SizedBox(
    height: LumemorMetrics.memorySegmentHeight,
    child: Row(
      children: [
        for (var index = 0; index < _total; index++) ...[
          if (index > 0) const SizedBox(width: LumemorMetrics.memorySegmentGap),
          Expanded(
            child: _Segment(
              key: ValueKey('memory-segment-$index'),
              fill: _fillFor(index),
              ink: ink,
            ),
          ),
        ],
      ],
    ),
  );

  double _fillFor(int index) {
    if (index < _index) return 1;
    if (index > _index) return 0;
    final ratio =
        _elapsed.inMilliseconds / LumemorMotion.memorySlide.inMilliseconds;
    return ratio.clamp(0.0, 1.0);
  }

  Widget _gridFace(AlbumDetailData data) {
    final headers = ref.watch(thumbnailHeadersProvider);
    final ink = context.colors.mediaInk;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return _nightScaffold(
      PopScope(
        // The grid is a face of the player, not a route: the system back
        // returns to playback before it closes the player.
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _showPlayback();
        },
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(top: topInset),
              child: SizedBox(
                height: LumemorMetrics.topBarHeight,
                child: Row(
                  children: [
                    const SizedBox(width: 4),
                    LumemorIconButton(
                      key: const ValueKey('memory-back'),
                      icon: Icons.arrow_back_rounded,
                      semanticLabel: context.t('action_back'),
                      color: ink,
                      onPressed: _showPlayback,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: LumemorType.sectionTitle.copyWith(
                                color: ink,
                              ),
                            ),
                            Text(
                              context.t('mobile_memory_all'),
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: LumemorType.bodyFamily,
                                fontSize: 11.5,
                                color: ink.withValues(alpha: .60),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: LumemorMetrics.tapTarget + 8),
                  ],
                ),
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  lumemorWallSliver(
                    context: context,
                    assets: data.items,
                    imageHeaders: headers,
                    onTap: (index) => LumemorViewerPage.open(
                      context,
                      assets: data.items,
                      index: index,
                      backLabel: context.t('action_back'),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: bottomInset + 16)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyFace() => Scaffold(
    backgroundColor: context.colors.page,
    body: SafeArea(
      child: Column(
        children: [
          _closeBar(context.t('common_close')),
          Expanded(
            child: LumemorStateView(
              icon: Icons.auto_awesome_outlined,
              body: context.t('mobile_memory_empty'),
              action: TextButton(
                onPressed: _close,
                child: Text(context.t('unreachable_action')),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// The contract's one 404 face (unknown id, deleted, or a withdrawn share)
  /// with no title, no name and no cover: existence itself would be a leak
  /// (§7.33).
  Widget _goneFace() => Scaffold(
    backgroundColor: context.colors.page,
    body: SafeArea(
      child: Column(
        children: [
          _closeBar(context.t('common_close')),
          Expanded(
            child: LumemorStateView(
              icon: Icons.error_outline_rounded,
              title: context.t('unreachable_title'),
              body: context.t('unreachable_body'),
              action: TextButton(
                onPressed: _close,
                child: Text(context.t('unreachable_action')),
              ),
              footnote: context.t('unreachable_footnote'),
            ),
          ),
        ],
      ),
    ),
  );

  /// Anything that is not the contract's 404 is a real failure: retry, and
  /// still no name until the read succeeds.
  Widget _errorFace() => Scaffold(
    backgroundColor: context.colors.page,
    body: SafeArea(
      child: Column(
        children: [
          _closeBar(context.t('common_close')),
          Expanded(
            child: LumemorStateView.error(
              body: context.t('internal'),
              action: TextButton(
                onPressed: () =>
                    ref.invalidate(memoryProvider(widget.memoryId)),
                child: Text(context.t('action_retry')),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _loadingFace() => Scaffold(
    backgroundColor: context.colors.page,
    body: SafeArea(
      child: Column(
        children: [
          _closeBar(context.t('common_close')),
          Expanded(
            child: LumemorStateView.loading(
              body: context.t('mobile_memory_loading'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _closeBar(String label) => Padding(
    padding: const EdgeInsets.only(left: 4, top: 4),
    child: Row(
      children: [
        LumemorIconButton(
          key: const ValueKey('memory-close'),
          icon: Icons.close_rounded,
          semanticLabel: label,
          onPressed: _close,
        ),
      ],
    ),
  );
}

/// One photo of the reel: contained on the night ground, with the memory's
/// deterministic gradient standing in while the preview is absent or fails.
class _StagePhoto extends StatelessWidget {
  const _StagePhoto({
    required this.asset,
    required this.url,
    required this.headers,
  });

  final PhotoAsset asset;
  final String url;
  final Map<String, String> headers;

  @override
  Widget build(BuildContext context) {
    final gradient = DecoratedBox(
      decoration: BoxDecoration(gradient: memoryGradientFor(asset.id)),
    );
    return Image.network(
      url,
      headers: headers,
      fit: BoxFit.contain,
      cacheWidth: 1080,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSync) =>
          frame == null && !wasSync ? gradient : child,
      errorBuilder: (context, error, stack) => gradient,
    );
  }
}

/// One segment of the progress bar: a 26% ink track with the elapsed part
/// filled in ink (the sample's two alphas over the palette's white).
class _Segment extends StatelessWidget {
  const _Segment({super.key, required this.fill, required this.ink});

  final double fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(LumemorRadii.pill),
      child: Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: ink.withValues(alpha: .26))),
          FractionallySizedBox(
            widthFactor: fill.clamp(0.0, 1.0),
            heightFactor: 1,
            child: ColoredBox(color: ink.withValues(alpha: .95)),
          ),
        ],
      ),
    );
  }
}

/// One tap zone of the stage: previous, toggle, next.
class _Zone extends StatelessWidget {
  const _Zone({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: const SizedBox.expand(),
      ),
    );
  }
}
