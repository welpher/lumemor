import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import 'wordmark.dart';

/// The launch state (brand §5.1, mobile IA §7.21): four blank tiles of photo
/// paper, the ink blooming from each tile's centre with the gold tile last,
/// then the wordmark rising.
///
/// The web draws the same composition from `app.html`'s inline CSS. This is
/// the mobile arm of the ONE timeline, so the constants below are the block's
/// constants, not this file's taste -- `test/launch_test.dart` pins each of
/// them and the composition's geometry.
///
/// Everything is painted, never a bitmap: four rounded rectangles whose ink
/// is a clipped disc, so the mark is sharp at every density. The wordmark is
/// the same vector the web shell carries.
///
/// It is mounted once, by the app's root, on a cold start. Nothing here
/// listens to the app lifecycle: a resume from the background is not a cold
/// start and never replays the sequence.
class LumemorLaunch extends StatefulWidget {
  const LumemorLaunch({super.key, required this.ready, this.onGone});

  /// Whether the app's own content has painted its first frame. The overlay
  /// exits once this is true AND the shortest beat has elapsed.
  final ValueListenable<bool> ready;

  /// Called once the fade has finished and the overlay is gone.
  final VoidCallback? onGone;

  // ---- the block's timeline (brand §5.1) --------------------------------

  /// One tile's develop; the gold tile runs [goldDevelop].
  static const Duration tileDevelop = Duration(milliseconds: 520);
  static const Duration goldDevelop = Duration(milliseconds: 600);

  /// The ink's staggers, in the composition's slot order. The gold tile is
  /// the third slot and takes the last stagger.
  static const List<Duration> staggers = [
    Duration.zero,
    Duration(milliseconds: 80),
    Duration(milliseconds: 160),
    Duration(milliseconds: 280),
  ];

  /// The wordmark: a 620ms hold, then a 280ms rise.
  static const Duration wordDelay = Duration(milliseconds: 620);
  static const Duration wordRise = Duration(milliseconds: 280);

  /// The shortest beat: early data does not skip it.
  static const Duration shortestBeat = Duration(milliseconds: 900);

  /// The exit's fade, after which the overlay is removed.
  static const Duration fadeOut = Duration(milliseconds: 250);

  /// The waiting line, on the settled mark.
  static const Duration waitingLine = Duration(milliseconds: 2500);

  // ---- the composition (brand §5.1) -------------------------------------

  /// The launch lockup's own metrics: a 128 icon, a 148 wordmark and 18
  /// between them. It is deliberately not the vertical lockup's 0.34 ratio.
  ///
  /// The sizes are FIXED, unlike the specimen's `clamp()`. A native launch
  /// screen cannot express a viewport-relative size, so a responsive Flutter
  /// lockup would put its paper tiles a few pixels off the ones the system
  /// splash just painted -- a visible jump in the one moment this block
  /// exists to make seamless. The spec's numbers are what both platforms
  /// paint, at every width.
  static const double iconSize = 128;
  static const double wordmarkWidth = 148;
  static const double gap = 18;

  /// The wordmark's rendered height, from the vector's own viewBox.
  static double get wordmarkHeight =>
      wordmarkWidth *
      LumemorWordmark.viewBox.height /
      LumemorWordmark.viewBox.width;

  /// The whole lockup's height: icon + gap + wordmark. Both the native launch
  /// screen's mark asset and this composition are centred as ONE box of this
  /// size, which is what makes the hand-over move nothing.
  static double get lockupHeight => iconSize + gap + wordmarkHeight;

  /// The four tile boxes as fractions of the icon: (left, top, width,
  /// height), the specimen's percentages. The order is the Stacks' paint
  /// order, and the ink delays follow [staggers].
  static const List<(double, double, double, double)> tiles = [
    (0.109375, 0.109375, 0.40565, 0.33052), // t1, top-left
    (0.57512, 0.109375, 0.3155, 0.33052), // t2, top-right
    (0.57512, 0.5, 0.3155, 0.40565), // t4, bottom-right
    (0.109375, 0.5, 0.40565, 0.40565), // t3, bottom-left -- the gold tile
  ];

  /// The gold tile's slot index (it develops last).
  static const int goldTile = 3;

  @override
  State<LumemorLaunch> createState() => _LumemorLaunchState();
}

class _LumemorLaunchState extends State<LumemorLaunch>
    with TickerProviderStateMixin {
  /// The develop runs as four intervals over one clock: the last ink starts
  /// at 280ms and runs 600ms, so the controller's full length is 880ms.
  late final AnimationController _develop = AnimationController(
    vsync: this,
    duration: LumemorLaunch.staggers.last + LumemorLaunch.goldDevelop,
  );

  /// The wordmark's rise: its own controller, so the 620ms hold is a timer
  /// rather than a slice of the develop's clock.
  late final AnimationController _word = AnimationController(
    vsync: this,
    duration: LumemorLaunch.wordRise,
  );

  /// The exit's opacity.
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: LumemorLaunch.fadeOut,
  );

  final List<Timer> _timers = [];
  bool _beatElapsed = false;
  bool _waitingLine = false;
  bool _exiting = false;
  bool _gone = false;

  void _after(Duration delay, VoidCallback work) {
    _timers.add(
      Timer(delay, () {
        if (mounted) work();
      }),
    );
  }

  @override
  void initState() {
    super.initState();
    widget.ready.addListener(_maybeExit);
    _develop.forward();
    _after(LumemorLaunch.wordDelay, () {
      if (!_exiting) _word.forward();
    });
    _after(LumemorLaunch.waitingLine, () {
      if (!_exiting) setState(() => _waitingLine = true);
    });
    // The beat starts at the overlay's own first frame: the frame the eye
    // sees first is the blank paper, not a mid-animation slice of it.
    _after(LumemorLaunch.shortestBeat, () {
      _beatElapsed = true;
      _maybeExit();
    });
    _maybeExit();
  }

  @override
  void dispose() {
    widget.ready.removeListener(_maybeExit);
    for (final timer in _timers) {
      timer.cancel();
    }
    _develop.dispose();
    _word.dispose();
    _fade.dispose();
    super.dispose();
  }

  /// The exit needs both halves: the content painted, and the beat elapsed.
  void _maybeExit() {
    if (_exiting || _gone || !widget.ready.value || !_beatElapsed) return;
    _exiting = true;
    for (final timer in _timers) {
      timer.cancel();
    }
    _fade.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _gone = true);
      widget.onGone?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_gone) return const SizedBox.shrink();
    final colors = context.colors;
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0).animate(_fade),
      child: ColoredBox(
        color: colors.page,
        child: Center(
          child: SizedBox(
            // The lockup is centred AS ONE BOX, exactly the box the native
            // launch screen centres: its own mark asset is 128 x
            // lockupHeight. That is what keeps the hand-over still -- the
            // paper tiles land where the system splash left them.
            width: LumemorLaunch.iconSize,
            height: LumemorLaunch.lockupHeight,
            child: Stack(
              // The waiting line hangs BELOW the lockup (the specimen's
              // `top: calc(100% + 20px)`), so it never shifts the mark.
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: LumemorLaunch.iconSize,
                      height: LumemorLaunch.iconSize,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (
                            var slot = 0;
                            slot < LumemorLaunch.tiles.length;
                            slot++
                          )
                            _tile(slot, LumemorLaunch.iconSize, colors),
                        ],
                      ),
                    ),
                    const SizedBox(height: LumemorLaunch.gap),
                    SizedBox(
                      width: LumemorLaunch.wordmarkWidth,
                      height: LumemorLaunch.wordmarkHeight,
                      child: _wordmark(),
                    ),
                  ],
                ),
                Positioned(
                  top: LumemorLaunch.lockupHeight + 20,
                  left: LumemorLaunch.iconSize / 2 - 200,
                  width: 400,
                  child: Opacity(
                    opacity: _waitingLine ? 1 : 0,
                    child: Text(
                      context.t('splash_loading'),
                      textAlign: TextAlign.center,
                      style: LumemorType.caption.copyWith(
                        fontSize: 13,
                        color: colors.textFaint,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _wordmark() {
    // The rise is the specimen's keyframe: opacity 0 -> 1 and a 6px lift,
    // on the same ease the develop uses.
    const curve = Cubic(0.22, 1, 0.36, 1);
    final progress = _word.drive<double>(CurveTween(curve: curve));
    return FadeTransition(
      opacity: progress,
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, child) {
          final offset = 6 * (1 - progress.value);
          return Transform.translate(offset: Offset(0, offset), child: child);
        },
        child: LumemorWordmark(color: context.colors.text),
      ),
    );
  }

  /// One tile: blank paper under an ink disc clipped to the tile's rounded
  /// rectangle, the disc growing from the tile's centre.
  Widget _tile(int slot, double icon, LumemorColors colors) {
    final (left, top, width, height) = LumemorLaunch.tiles[slot];
    final develop = _developInterval(slot);
    return Positioned(
      left: left * icon,
      top: top * icon,
      width: width * icon,
      height: height * icon,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(icon * 0.07),
        child: ColoredBox(
          // The blank photo paper: the specimen's text-over-page mix.
          color: lumemorMix(colors.text, colors.page, 0.08),
          child: AnimatedBuilder(
            animation: develop,
            builder: (context, _) {
              final t = develop.value;
              // The disc grows to 80% of the tile's long side; the blur
              // leaves over the last fifth of the develop (the specimen's
              // 78% keyframe).
              final disc = t * 0.8;
              final blur = math.max(0.0, 1 - t / 0.78) * 4;
              final ink = (t / 0.35).clamp(0.0, 1.0);
              return Opacity(
                opacity: ink,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                  child: ClipPath(
                    clipper: _DiscClipper(
                      centre: const Offset(0.5, 0.55),
                      fraction: disc,
                    ),
                    child: ColoredBox(
                      color: _ink(slot, colors),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// One tile's share of the develop clock: it starts at its stagger and runs
  /// its own duration (the gold tile's 600ms).
  Animation<double> _developInterval(int slot) {
    final total = _develop.duration!.inMilliseconds;
    final start = LumemorLaunch.staggers[slot].inMilliseconds / total;
    final length =
        (slot == LumemorLaunch.goldTile
                ? LumemorLaunch.goldDevelop
                : LumemorLaunch.tileDevelop)
            .inMilliseconds /
        total;
    return _develop.drive<double>(
      CurveTween(
        curve: Interval(
          start,
          math.min(1.0, start + length),
          curve: const Cubic(0.22, 1, 0.36, 1),
        ),
      ),
    );
  }

  /// The four ink fills: the identity asset's own colours, never a control
  /// token (both sets live in tokens.dart beside the palette).
  Color _ink(int slot, LumemorColors colors) {
    final fills = colors.page == LumemorColors.dark.page
        ? LumemorMarkTiles.dark
        : LumemorMarkTiles.light;
    return fills[slot];
  }
}

/// Clips to a circle whose radius is a fraction of the box's longer side,
/// centred at a normalized point.
class _DiscClipper extends CustomClipper<Path> {
  const _DiscClipper({required this.centre, required this.fraction});

  final Offset centre;
  final double fraction;

  @override
  Path getClip(Size size) {
    final point = Offset(centre.dx * size.width, centre.dy * size.height);
    final radius = math.max(size.width, size.height) * fraction;
    return Path()..addOval(Rect.fromCircle(center: point, radius: radius));
  }

  @override
  bool shouldReclip(_DiscClipper oldClipper) =>
      oldClipper.centre != centre || oldClipper.fraction != fraction;
}
