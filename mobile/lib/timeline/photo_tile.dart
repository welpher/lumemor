import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/timeline_models.dart';
import 'gradients.dart';
import 'live_badge.dart';

/// One square wall tile: long-press (420ms) is the selection entry, a tap
/// toggles while selecting. The selected tile retreats to 0.9 behind a 12
/// radius and a 3px accent ring; the check circle fills.
class LumemorPhotoTile extends StatefulWidget {
  const LumemorPhotoTile({
    super.key,
    required this.asset,
    required this.selecting,
    required this.selected,
    required this.imageHeaders,
    required this.onTap,
    required this.onLongPress,
    this.badge,
  });

  final PhotoAsset asset;
  final bool selecting;
  final bool selected;
  final Map<String, String> imageHeaders;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// A small corner pill over the photo (the trash page's "N days left").
  /// Null on every other wall, so their tiles are unchanged.
  final String? badge;

  @override
  State<LumemorPhotoTile> createState() => _LumemorPhotoTileState();
}

class _LumemorPhotoTileState extends State<LumemorPhotoTile> {
  Timer? _longPressTimer;
  bool _longPressFired = false;
  Offset? _downPosition;
  bool _focused = false;

  /// A pointer rests on the tile: the check circle comes out (§7.17's second
  /// entrance). Touch never sets it, so the phone's faces are unchanged.
  bool _hovering = false;

  @override
  void dispose() {
    _longPressTimer?.cancel();
    super.dispose();
  }

  void _startLongPress(PointerDownEvent event) {
    if (event.buttons != kPrimaryButton &&
        event.kind != PointerDeviceKind.touch) {
      return;
    }
    _longPressFired = false;
    _downPosition = event.position;
    _longPressTimer?.cancel();
    _longPressTimer = Timer(LumemorMotion.longPress, () {
      _longPressFired = true;
      widget.onLongPress();
    });
  }

  void _cancelLongPress([PointerEvent? event]) {
    _longPressTimer?.cancel();
    _longPressTimer = null;
    _downPosition = null;
    if (event is PointerCancelEvent) _longPressFired = false;
  }

  /// A scroll that starts on a tile must not turn into a selection entry:
  /// the 420ms timer dies as soon as the finger leaves the press slop.
  void _onPointerMove(PointerMoveEvent event) {
    final origin = _downPosition;
    if (origin == null) return;
    if ((event.position - origin).distance > 8) {
      _longPressTimer?.cancel();
      _longPressTimer = null;
    }
  }

  void _handleTapCancel() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
    _longPressFired = false;
  }

  void _handleTap() {
    if (_longPressFired) {
      _longPressFired = false;
      return;
    }
    widget.onTap();
  }

  /// The hover circle's own tap is the SAME entrance as the long press: while
  /// selecting it toggles, and when nothing is selected it starts the
  /// selection with this tile. One state, two entrances (§7.17).
  void _handleCheck() {
    if (widget.selecting) {
      widget.onTap();
    } else {
      widget.onLongPress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = widget.selected;
    final showCheck = widget.selecting || _hovering;
    return Semantics(
      button: true,
      selected: selected,
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleTap();
              return null;
            },
          ),
        },
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovering = true),
          onExit: (_) => setState(() => _hovering = false),
          child: Listener(
            onPointerDown: _startLongPress,
            onPointerMove: _onPointerMove,
            onPointerUp: _cancelLongPress,
            onPointerCancel: _cancelLongPress,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _handleTap,
              onTapCancel: _handleTapCancel,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: AnimatedScale(
                      scale: selected ? LumemorMetrics.selectedScale : 1,
                      duration: LumemorMotion.base,
                      curve: Curves.easeOut,
                      child: AnimatedContainer(
                        duration: LumemorMotion.base,
                        curve: Curves.easeOut,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            selected ? LumemorRadii.control : 0,
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: colors.accent,
                                    spreadRadius: LumemorMetrics.selectedRing,
                                  ),
                                ]
                              : null,
                        ),
                        child: _Subject(
                          asset: widget.asset,
                          headers: widget.imageHeaders,
                        ),
                      ),
                    ),
                  ),
                  // The pointer's wash: the sample's bottom-up ink over the
                  // hovered tile, so the corner's circle reads on any photo.
                  if (_hovering && !widget.selecting)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                LumemorPalette.night.withValues(alpha: .28),
                                LumemorPalette.night.withValues(alpha: 0),
                              ],
                              stops: const [0, .55],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_focused)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: colors.accent, width: 2),
                            borderRadius: BorderRadius.circular(
                              LumemorRadii.control,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (widget.badge != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Semantics(
                        label: widget.badge,
                        excludeSemantics: true,
                        child: _CornerBadge(text: widget.badge!),
                      ),
                    ),
                  if (widget.asset.isLivePhoto)
                    Positioned(
                      top: widget.badge == null ? 6 : 34,
                      right: 6,
                      child: Semantics(
                        label: context.t('asset_live_photo_label'),
                        child: LumemorLiveBadge(color: colors.mediaInk),
                      ),
                    ),
                  // The pointer's selection hit box: a 44px square at the tile's corner,
                  // live only while the circle is showing. It paints nothing, so the tile's
                  // face -- and the phone's goldens -- are untouched; the circle itself
                  // stays the tile's own mark.
                  Positioned(
                    top: 0,
                    left: 0,
                    child: IgnorePointer(
                      ignoring: !showCheck,
                      // Pointer-only: the tile's own activate action already
                      // carries the state, and the catalog has no separate
                      // "select this photo" sentence to announce.
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _handleCheck,
                        child: const SizedBox(
                          width: LumemorMetrics.tapTarget,
                          height: LumemorMetrics.tapTarget,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: showCheck ? 1 : 0,
                        duration: LumemorMotion.fast,
                        child: _CheckCircle(selected: selected),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Subject extends StatelessWidget {
  const _Subject({required this.asset, required this.headers});

  final PhotoAsset asset;
  final Map<String, String> headers;

  @override
  Widget build(BuildContext context) {
    final gradient = DecoratedBox(
      decoration: BoxDecoration(gradient: placeholderGradientFor(asset.id)),
    );
    final url = asset.thumbnailUrl;
    if (url == null) return gradient;
    return Image.network(
      url,
      headers: headers,
      fit: BoxFit.cover,
      cacheWidth: 300,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSync) =>
          frame == null && !wasSync ? gradient : child,
      errorBuilder: (context, error, stack) => gradient,
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: selected
            ? colors.accent
            : LumemorPalette.night.withValues(alpha: .18),
        shape: BoxShape.circle,
        border: Border.all(
          color: selected
              ? colors.accent
              : colors.mediaInk.withValues(alpha: .92),
          width: 1.6,
        ),
        boxShadow: selected
            ? null
            : [
                BoxShadow(
                  color: LumemorPalette.night.withValues(alpha: .25),
                  offset: const Offset(0, 1),
                  blurRadius: 3,
                ),
              ],
      ),
      alignment: Alignment.center,
      child: selected
          ? Icon(Icons.check_rounded, size: 13, color: colors.accentOn)
          : const SizedBox.shrink(),
    );
  }
}

/// The corner pill over a trash tile: "N days left" (§7.20). It sits on the
/// photo, so its ground is ink independent of the theme.
class _CornerBadge extends StatelessWidget {
  const _CornerBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: LumemorPalette.night.withValues(alpha: .58),
        borderRadius: BorderRadius.circular(LumemorRadii.pill),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontFamily: LumemorType.bodyFamily,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          height: 1.1,
          color: context.colors.mediaInk,
        ),
      ),
    );
  }
}
