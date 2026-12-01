import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/timeline_models.dart';
import 'gradients.dart';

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
  });

  final PhotoAsset asset;
  final bool selecting;
  final bool selected;
  final Map<String, String> imageHeaders;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  State<LumemorPhotoTile> createState() => _LumemorPhotoTileState();
}

class _LumemorPhotoTileState extends State<LumemorPhotoTile> {
  Timer? _longPressTimer;
  bool _longPressFired = false;
  Offset? _downPosition;
  bool _focused = false;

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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = widget.selected;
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
                if (widget.asset.isLivePhoto)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Semantics(
                      label: context.t('asset_live_photo_label'),
                      child: _LivePhotoBadge(color: colors.mediaInk),
                    ),
                  ),
                Positioned(
                  top: 6,
                  left: 6,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: widget.selecting ? 1 : 0,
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

/// The Live Photo mark: a dashed ring with a solid centre, top-right.
class _LivePhotoBadge extends StatelessWidget {
  const _LivePhotoBadge({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(15, 15),
      painter: _LivePhotoPainter(color),
    );
  }
}

class _LivePhotoPainter extends CustomPainter {
  _LivePhotoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    const segments = 8;
    const gap = 0.16;
    final radius = size.width / 2 - 0.8;
    for (var index = 0; index < segments; index++) {
      final start = index * (2 * 3.141592653589793 / segments) + gap;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        2 * 3.141592653589793 / segments - gap * 2,
        false,
        ring,
      );
    }
    canvas.drawCircle(center, size.width * 0.16, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LivePhotoPainter oldDelegate) =>
      oldDelegate.color != color;
}
