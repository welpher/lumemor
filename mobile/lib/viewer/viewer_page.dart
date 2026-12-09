import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/people_models.dart';
import '../repository/people_repository.dart';
import '../repository/timeline_models.dart';
import '../repository/viewer_models.dart';
import '../repository/viewer_repository.dart';
import '../shell/adaptive.dart';
import '../shell/bottom_sheet.dart';
import '../shell/toast.dart';
import '../people/person_detail_page.dart';
import '../timeline/gradients.dart';
import 'favorite_state.dart';
import 'live_video.dart';

/// The viewer (§7.9): full screen, no tab bar, the media contained and the
/// chrome floating over it.
///
/// No filename is ever rendered (the web's §7.56 rule): the photo is the
/// header. A horizontal drag follows the finger and changes photo once it
/// crosses 48px; a long press plays the motion and releasing stops it; the
/// top bar's play key is the gesture's discoverable twin and runs one pass.
class LumemorViewerPage extends ConsumerStatefulWidget {
  const LumemorViewerPage({
    super.key,
    required this.assets,
    this.initialIndex = 0,
    this.backLabel,
  });

  final List<PhotoAsset> assets;
  final int initialIndex;
  final String? backLabel;

  /// Pushes the viewer over the current route (the shell's tab bar stays
  /// behind it -- a full-screen face has no tabs).
  static void open(
    BuildContext context, {
    required List<PhotoAsset> assets,
    required int index,
    String? backLabel,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LumemorViewerPage(
          assets: assets,
          initialIndex: index,
          backLabel: backLabel,
        ),
      ),
    );
  }

  @override
  ConsumerState<LumemorViewerPage> createState() => _LumemorViewerPageState();
}

class _LumemorViewerPageState extends ConsumerState<LumemorViewerPage>
    with SingleTickerProviderStateMixin {
  late int _index = widget.assets.isEmpty
      ? 0
      : widget.initialIndex.clamp(0, widget.assets.length - 1);

  /// The heart's flag: this session's own edit first, the timeline
  /// payload's value otherwise (see favorite_state.dart).
  late bool _favorite = _favoriteOf(_asset);

  bool _favoriteOf(PhotoAsset asset) => ref
      .read(favoriteOverridesProvider.notifier)
      .flagOf(asset.id, asset.isFavorite);

  /// The drag's live offset (finger-following) and the settle animation that
  /// carries it to 0 or to one page over.
  double _dx = 0;
  double _stageWidth = 0;
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: LumemorMotion.base,
  );
  double _settleFrom = 0;
  double _settleTo = 0;
  VoidCallback? _onSettled;

  /// The motion: one pass at a time, its progress on the 3px line.
  final ValueNotifier<double> _progress = ValueNotifier(0);
  bool _playing = false;
  int _playToken = 0;
  bool _playFromGesture = false;

  Timer? _holdTimer;
  Offset? _holdOrigin;

  PhotoAsset get _asset => widget.assets[_index];

  AssetDetailRequest get _request =>
      AssetDetailRequest(assetId: _asset.id, locale: context.i18n.locale);

  bool get _canPlay => _asset.isLivePhoto || _asset.isVideo;

  @override
  void initState() {
    super.initState();
    _settle.addListener(_tickSettle);
    _settle.addStatusListener(_finishSettle);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _settle.dispose();
    _progress.dispose();
    super.dispose();
  }

  // ---- the horizontal gesture -------------------------------------------------

  void _tickSettle() {
    final eased = Curves.easeOut.transform(_settle.value);
    setState(() => _dx = _settleFrom + (_settleTo - _settleFrom) * eased);
  }

  void _finishSettle(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final done = _onSettled;
    _onSettled = null;
    done?.call();
  }

  void _animateTo(double target, {VoidCallback? onSettled}) {
    _settleFrom = _dx;
    _settleTo = target;
    _onSettled = onSettled;
    _settle.forward(from: 0);
  }

  /// A real movement ends the hold: the finger wanted the next photo, not the
  /// motion. (The drag recognizer also starts on a stationary press in this
  /// stage, which must not cancel the hold -- hence the cancel here, not in
  /// `onDragStart`.)
  void _onDragUpdate(DragUpdateDetails details) {
    _cancelHold();
    _settle.stop();
    setState(() => _dx += details.delta.dx);
  }

  void _onDragEnd(DragEndDetails details) {
    final forward = _dx < 0;
    final hasNeighbour = forward
        ? _index < widget.assets.length - 1
        : _index > 0;
    if (_dx.abs() < LumemorMetrics.viewerSwipeThreshold || !hasNeighbour) {
      _animateTo(0);
      return;
    }
    _animateTo(
      forward ? -_stageWidth : _stageWidth,
      onSettled: () {
        setState(() {
          _index += forward ? 1 : -1;
          _dx = 0;
          _favorite = _favoriteOf(_asset);
        });
        _stopMotion(reset: true);
      },
    );
  }

  // ---- the held motion --------------------------------------------------------

  void _startHold(PointerDownEvent event) {
    if (!_canPlay) return;
    _holdOrigin = event.position;
    _holdTimer?.cancel();
    _holdTimer = Timer(LumemorMotion.longPress, () {
      _playFromGesture = true;
      _playMotion();
    });
  }

  void _moveHold(PointerMoveEvent event) {
    final origin = _holdOrigin;
    if (origin == null) return;
    if ((event.position - origin).distance > 8) _cancelHold();
  }

  void _cancelHold([PointerEvent? event]) {
    _holdTimer?.cancel();
    _holdTimer = null;
    _holdOrigin = null;
    if (_playFromGesture) {
      _playFromGesture = false;
      _stopMotion();
    }
  }

  // ---- the motion's controls --------------------------------------------------

  void _playMotion() {
    if (!_canPlay) return;
    final detail = ref.read(assetDetailProvider(_request)).value;
    // The tile's own component id makes the hold work before the detail read
    // lands; the detail's id is the same link when it does.
    final motionId =
        detail?.motionAssetId ??
        _asset.liveVideoId ??
        (_asset.isVideo ? _asset.id : null);
    if (motionId == null) {
      // The detail has not landed yet (its motion id is the link), or the
      // asset has no paired row: the play key waits for the honest id.
      _stopMotion();
      return;
    }
    setState(() {
      _playing = true;
      _playToken++;
      _progress.value = 0;
    });
  }

  /// The id whose stream is the motion: the detail's link, the tile's own
  /// component id, or -- for a standalone video -- the asset itself.
  String? _motionId(AssetDetailData? detail, PhotoAsset asset) =>
      detail?.motionAssetId ??
      asset.liveVideoId ??
      (asset.isVideo ? asset.id : null);

  void _stopMotion({bool reset = false}) {
    if (!_playing && !reset) return;
    setState(() => _playing = false);
    _progress.value = 0;
  }

  Future<void> _toggleFavorite() async {
    final next = !_favorite;
    final assetId = _asset.id;
    setState(() => _favorite = next);
    try {
      await ref
          .read(viewerRepositoryProvider)
          .setFavorite(assetId, favorite: next);
      // The edit outlives this visit: the payload still says the old
      // value, so the next seed (a swipe back, a re-entry) must consult
      // the override.
      ref.read(favoriteOverridesProvider.notifier).set(assetId, next);
    } catch (_) {
      if (!mounted) return;
      setState(() => _favorite = !next);
      showLumemorToast(context, context.t('internal'));
    }
  }

  void _openInfo() {
    showLumemorSheet<void>(
      context,
      title: context.t('viewer_info_title'),
      child: _InfoSheet(request: _request),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.assets.isEmpty) return const SizedBox.shrink();
    final session = ref.watch(sessionProvider);
    final headers = ref.watch(thumbnailHeadersProvider);
    final detail = ref.watch(assetDetailProvider(_request)).value;
    final layout = LumemorLayout.of(context);
    final rail = layout.isWide;

    final stage = Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: _onDragEnd,
            child: Listener(
              onPointerDown: _startHold,
              onPointerMove: _moveHold,
              onPointerUp: _cancelHold,
              onPointerCancel: _cancelHold,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _stageWidth = constraints.maxWidth;
                  return Stack(
                    children: [
                      if (_index > 0)
                        _positioned(
                          asset: widget.assets[_index - 1],
                          left: -constraints.maxWidth + _dx,
                          detail: null,
                          session: session,
                          headers: headers,
                        ),
                      _positioned(
                        asset: _asset,
                        left: _dx,
                        detail: detail,
                        session: session,
                        headers: headers,
                      ),
                      if (_index < widget.assets.length - 1)
                        _positioned(
                          asset: widget.assets[_index + 1],
                          left: constraints.maxWidth + _dx,
                          detail: null,
                          session: session,
                          headers: headers,
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        _topBar(context, rail: rail),
        _bottomBar(context, rail: rail),
        if (_playing)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: LumemorMetrics.liveProgressHeight,
            child: _progressLine(context),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: LumemorPalette.night,
      body: rail
          // The web's shape (§7.17): the media on the left, a 360 info rail on
          // the right, so the facts are beside the photo instead of under it.
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: stage),
                SizedBox(
                  key: const ValueKey('viewer-info-rail'),
                  width: LumemorMetrics.viewerRailWidth,
                  child: _InfoRail(request: _request),
                ),
              ],
            )
          : stage,
    );
  }

  Widget _positioned({
    required PhotoAsset asset,
    required double left,
    required AssetDetailData? detail,
    required Session session,
    required Map<String, String> headers,
  }) {
    final isCurrent = asset.id == _asset.id;
    return Positioned(
      left: left,
      top: 0,
      bottom: 0,
      width: _stageWidth,
      child: _Stage(
        asset: asset,
        previewUrl: session.previewUrl(asset.id),
        headers: headers,
        detail: isCurrent ? detail : null,
        playing: isCurrent && _playing,
        playToken: _playToken,
        playUrl: isCurrent && _playing
            ? session.playUrl(_motionId(detail, asset) ?? asset.id)
            : null,
        onProgress: (value) => _progress.value = value,
        onFinished: () => _stopMotion(),
        onFailed: () {
          _stopMotion();
          if (mounted) {
            showLumemorToast(context, context.t('viewer_processing'));
          }
        },
      ),
    );
  }

  Widget _topBar(BuildContext context, {required bool rail}) {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(8, topInset + 8, 8, 32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              LumemorPalette.night.withValues(
                alpha: LumemorMetrics.viewerTopScrim,
              ),
              LumemorPalette.night.withValues(alpha: 0),
            ],
          ),
        ),
        child: Row(
          children: [
            _StageButton(
              icon: Icons.arrow_back_rounded,
              label: widget.backLabel ?? context.t('action_back'),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            const Spacer(),
            if (_canPlay)
              _StageButton(
                icon: _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                label: _playing
                    ? (_asset.isVideo
                          ? context.t('memories_pause_action')
                          : context.t('viewer_live_stop'))
                    : (_asset.isVideo
                          ? context.t('memories_play_action')
                          : context.t('viewer_live_play')),
                onPressed: () {
                  if (_playing) {
                    _stopMotion();
                  } else {
                    _playMotion();
                  }
                },
              ),
            _StageButton(
              icon: _favorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              label: _favorite
                  ? context.t('action_unfavorite')
                  : context.t('asset_favorite_label'),
              active: _favorite,
              onPressed: _toggleFavorite,
            ),
            // With the rail the facts are always on screen (§7.17), so the
            // info key would open what is already visible: it is not drawn.
            if (!rail)
              _StageButton(
                icon: Icons.info_outline_rounded,
                label: context.t('viewer_info_title'),
                onPressed: _openInfo,
              ),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar(BuildContext context, {required bool rail}) {
    final ink = context.colors.mediaInk;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          28,
          16,
          12 + bottomInset + LumemorMetrics.liveProgressHeight,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              LumemorPalette.night.withValues(
                alpha: LumemorMetrics.viewerBottomScrim,
              ),
              LumemorPalette.night.withValues(alpha: 0),
            ],
          ),
        ),
        child: Row(
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                '${_index + 1} / ${widget.assets.length}',
                style: TextStyle(
                  fontFamily: LumemorType.bodyFamily,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: ink.withValues(alpha: .8),
                ),
              ),
            ),
            const Spacer(),
            // The rail already holds the facts; the handle would open a sheet
            // over a page that does not need one.
            if (!rail)
              TextButton(
                onPressed: _openInfo,
                style: TextButton.styleFrom(
                  foregroundColor: ink.withValues(alpha: .9),
                  minimumSize: const Size(44, LumemorMetrics.tapTarget),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.t('viewer_info_section'),
                      style: const TextStyle(
                        fontFamily: LumemorType.bodyFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.expand_less_rounded, size: 16),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _progressLine(BuildContext context) {
    final ink = context.colors.mediaInk;
    return ValueListenableBuilder<double>(
      valueListenable: _progress,
      builder: (context, value, child) => Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: ink.withValues(alpha: .22))),
          FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            child: ColoredBox(color: ink.withValues(alpha: .9)),
          ),
        ],
      ),
    );
  }
}

/// One photo of the swipe stack: the contained still, the motion over it, the
/// face boxes inside the media's own rect.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.asset,
    required this.previewUrl,
    required this.headers,
    required this.detail,
    required this.playing,
    required this.playToken,
    required this.playUrl,
    required this.onProgress,
    required this.onFinished,
    required this.onFailed,
  });

  final PhotoAsset asset;
  final String previewUrl;
  final Map<String, String> headers;
  final AssetDetailData? detail;
  final bool playing;
  final int playToken;
  final String? playUrl;
  final ValueChanged<double> onProgress;
  final VoidCallback onFinished;
  final VoidCallback onFailed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stage = Size(constraints.maxWidth, constraints.maxHeight);
        final detail = this.detail;
        final aspect = (detail?.width ?? 0) > 0 && (detail?.height ?? 0) > 0
            ? detail!.width! / detail.height!
            : null;
        final media = aspect == null
            ? Offset.zero & stage
            : _containRect(stage, aspect);
        return Stack(
          children: [
            Positioned.fill(
              child: Image.network(
                previewUrl,
                headers: headers,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                frameBuilder: (context, child, frame, wasSync) =>
                    frame == null && !wasSync
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: placeholderGradientFor(asset.id),
                        ),
                      )
                    : child,
                errorBuilder: (context, error, stack) => DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: placeholderGradientFor(asset.id),
                  ),
                ),
              ),
            ),
            if (playing && playUrl != null)
              Positioned.fromRect(
                rect: media,
                child: KeyedSubtree(
                  key: ValueKey(playToken),
                  child: VideoPlayback(
                    url: Uri.parse(playUrl!),
                    headers: headers,
                    onProgress: onProgress,
                    onFinished: onFinished,
                    onFailed: onFailed,
                  ),
                ),
              ),
            if (!playing && detail != null)
              Positioned.fromRect(
                rect: media,
                child: _FaceBoxes(faces: detail.faces),
              ),
          ],
        );
      },
    );
  }
}

/// The contract's stream, behind the provider seam (tests swap the builder).
class VideoPlayback extends ConsumerWidget {
  const VideoPlayback({
    super.key,
    required this.url,
    required this.headers,
    required this.onProgress,
    required this.onFinished,
    required this.onFailed,
  });

  final Uri url;
  final Map<String, String> headers;
  final ValueChanged<double> onProgress;
  final VoidCallback onFinished;
  final VoidCallback onFailed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final builder = ref.watch(liveVideoBuilderProvider);
    return builder(
      url: url,
      headers: headers,
      onProgress: onProgress,
      onFinished: onFinished,
      onFailed: onFailed,
    );
  }
}

Rect _containRect(Size stage, double aspect) {
  final stageAspect = stage.width / stage.height;
  if (aspect > stageAspect) {
    final height = stage.width / aspect;
    return Rect.fromLTWH(0, (stage.height - height) / 2, stage.width, height);
  }
  final width = stage.height * aspect;
  return Rect.fromLTWH((stage.width - width) / 2, 0, width, stage.height);
}

/// The face boxes, drawn inside the media's own rect (§7.9). A named face
/// carries its name on the box; an unnamed one is a bare box.
class _FaceBoxes extends StatelessWidget {
  const _FaceBoxes({required this.faces});

  final List<FaceBox> faces;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.mediaInk;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          for (final face in faces)
            Positioned(
              left: face.x * constraints.maxWidth,
              top: face.y * constraints.maxHeight,
              width: face.width * constraints.maxWidth,
              height: face.height * constraints.maxHeight,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: ink.withValues(alpha: .85),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A floating stage button: a 44px circle of 14% ink over an 8px blur (§7.9's
/// `.m-glass`), because it is the one control that reads over a photo.
class _StageButton extends StatelessWidget {
  const _StageButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = colors.mediaInk;
    return Semantics(
      button: true,
      toggled: active,
      label: label,
      child: SizedBox(
        width: LumemorMetrics.tapTarget,
        height: LumemorMetrics.tapTarget,
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: LumemorMetrics.viewerGlassBlur,
              sigmaY: LumemorMetrics.viewerGlassBlur,
            ),
            child: ColoredBox(
              color: ink.withValues(alpha: .14),
              child: IconButton(
                onPressed: onPressed,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: LumemorMetrics.tapTarget,
                  height: LumemorMetrics.tapTarget,
                ),
                tooltip: null,
                icon: Icon(
                  icon,
                  size: 21,
                  color: active ? colors.accentSoft : ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The info sheet (§7.9): the facts the contract carries, one icon + value row
/// each (the web panel's own shape, §7.42 -- the sample's labels have no keys),
/// then the people chips. Below 1024 the facts are a sheet; from 1024 they are
/// the viewer's right rail (§7.17), the same body in a different container.
class _InfoSheet extends ConsumerWidget {
  const _InfoSheet({required this.request});

  final AssetDetailRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final async = ref.watch(assetDetailProvider(request));
    return async.when(
      loading: () => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Text(
          context.t('viewer_info_loading'),
          style: LumemorType.caption.copyWith(color: colors.textSoft),
        ),
      ),
      error: (error, stack) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Text(
          context.t('viewer_info_failed'),
          style: LumemorType.caption.copyWith(color: colors.textSoft),
        ),
      ),
      data: (detail) => _InfoBody(detail: detail),
    );
  }
}

/// The viewer's right rail on ≥1024: the same facts and the same chips as the
/// sheet, on the card ground, beside the photo rather than over it -- the
/// web's shape (§7.17).
class _InfoRail extends ConsumerWidget {
  const _InfoRail({required this.request});

  final AssetDetailRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final async = ref.watch(assetDetailProvider(request));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(left: BorderSide(color: colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text(
              context.t('viewer_info_title'),
              style: LumemorType.panelTitle.copyWith(color: colors.text),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: async.when(
                loading: () => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Text(
                    context.t('viewer_info_loading'),
                    style: LumemorType.caption.copyWith(color: colors.textSoft),
                  ),
                ),
                error: (error, stack) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Text(
                    context.t('viewer_info_failed'),
                    style: LumemorType.caption.copyWith(color: colors.textSoft),
                  ),
                ),
                data: (detail) => _InfoBody(detail: detail),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The facts: one row per fact the contract carries, then the people chips.
class _InfoBody extends StatelessWidget {
  const _InfoBody({required this.detail});

  final AssetDetailData detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = <(IconData, String)>[
      (Icons.calendar_today_outlined, _dateLine(context, detail)),
      if (detail.placeName != null) (Icons.place_outlined, detail.placeName!),
      if (detail.placeName == null && detail.latitude != null)
        (
          Icons.place_outlined,
          '${detail.latitude!.toStringAsFixed(4)}, '
              '${detail.longitude!.toStringAsFixed(4)}',
        ),
      if (detail.cameraLine != null)
        (Icons.photo_camera_outlined, detail.cameraLine!),
      if (detail.width != null && detail.height != null)
        (Icons.aspect_ratio_rounded, _sizeLine(context, detail)),
      if (detail.isLivePhoto)
        (Icons.motion_photos_on_outlined, context.t('asset_live_photo_label')),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                Icon(row.$1, size: 17, color: colors.textFaint),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    row.$2,
                    style: LumemorType.caption.copyWith(
                      fontSize: 14,
                      color: colors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: Text(
            context.t('nav_people'),
            style: LumemorType.caption.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: colors.textFaint,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
          child: detail.people.isEmpty
              ? Text(
                  context.t('viewer_faces_placeholder'),
                  style: LumemorType.caption.copyWith(color: colors.textSoft),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final person in detail.people)
                      _PersonChip(person: person),
                  ],
                ),
        ),
      ],
    );
  }

  String _dateLine(BuildContext context, AssetDetailData detail) {
    final date = formatDateTime(context, detail.takenAt);
    final zone = detail.takenAtZone;
    return zone == null || zone.isEmpty ? date : '$date · $zone';
  }

  String _sizeLine(BuildContext context, AssetDetailData detail) {
    final dimensions = '${detail.width} × ${detail.height}';
    final size = detail.fileSize;
    if (size == null || size <= 0) return dimensions;
    return '$dimensions · ${formatBytes(context, size)}';
  }
}

/// One person of the asset: the chip opens that person's page (the same
/// named-person surface the people tab pushes), resolved against the caller's
/// own list so the count it prints is the server's, not a guess.
class _PersonChip extends ConsumerWidget {
  const _PersonChip({required this.person});

  final ViewerPerson person;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    try {
      final named = await ref.read(namedPeopleProvider.future);
      NamedPerson? match;
      for (final candidate in named) {
        if (candidate.clusterId == person.clusterId) match = candidate;
      }
      if (!context.mounted) return;
      if (match == null) {
        showLumemorToast(context, context.t('person_not_found'));
        return;
      }
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => LumemorPersonDetailPage(person: match!),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      showLumemorToast(context, context.t('person_not_found'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Material(
      color: colors.accentSoft,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => _open(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 15,
                color: colors.accentSoftText,
              ),
              const SizedBox(width: 6),
              Text(
                person.name,
                style: TextStyle(
                  fontFamily: LumemorType.bodyFamily,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: colors.accentSoftText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
