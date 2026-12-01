import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import '../repository/timeline_models.dart';
import 'date_labels.dart';

/// The right-edge date scrubber (§7.3, 2026-11-30 pin): a 2px track with a
/// 3×26 accent handle, press to jump, drag to follow, ticks at the real month
/// offsets, a readout bubble only while dragging (fading 1s after release),
/// one light haptic per month crossing. No persistent labels, no tail pad.
class LumemorDateScrubber extends StatefulWidget {
  const LumemorDateScrubber({
    super.key,
    required this.controller,
    required this.months,
    required this.monthKeys,
  });

  final ScrollController controller;
  final List<MonthGroup> months;
  final List<GlobalKey> monthKeys;

  @override
  State<LumemorDateScrubber> createState() => _LumemorDateScrubberState();
}

class _LumemorDateScrubberState extends State<LumemorDateScrubber> {
  static const double _trackInset = 14;

  List<double> _offsets = const [];
  double _maxScroll = 0;
  bool _scrubbing = false;
  bool _bubbleVisible = false;
  double _dragRatio = 0;
  int _lastMonth = -1;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant LumemorDateScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
    }
    _scheduleMeasure();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    _hideTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted) return;
    final position = widget.controller.hasClients
        ? widget.controller.position
        : null;
    if (position != null &&
        (position.maxScrollExtent - _maxScroll).abs() > .5) {
      _scheduleMeasure();
    }
    setState(() {});
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final position = widget.controller.hasClients
          ? widget.controller.position
          : null;
      final maxScroll = position?.maxScrollExtent ?? 0;
      final offsets = <double>[];
      for (final key in widget.monthKeys) {
        final render = key.currentContext?.findRenderObject();
        if (render == null) continue;
        final viewport = RenderAbstractViewport.maybeOf(render);
        if (viewport == null) continue;
        offsets.add(viewport.getOffsetToReveal(render, 0).offset);
      }
      var changed = offsets.length != _offsets.length;
      if (!changed) {
        for (var i = 0; i < offsets.length; i++) {
          if ((offsets[i] - _offsets[i]).abs() > .5) {
            changed = true;
            break;
          }
        }
      }
      if (changed || (maxScroll - _maxScroll).abs() > .5) {
        setState(() {
          _offsets = offsets;
          _maxScroll = maxScroll;
        });
      }
    });
  }

  double get _currentPixels =>
      widget.controller.hasClients ? widget.controller.position.pixels : 0;

  double _ratioOf(int index) {
    if (_maxScroll <= 0 || index >= _offsets.length) return 0;
    return (_offsets[index] / _maxScroll).clamp(0.0, 1.0);
  }

  int _monthIndexAt(double ratio) {
    if (widget.months.isEmpty) return -1;
    var index = 0;
    for (var i = 0; i < widget.months.length; i++) {
      if (_ratioOf(i) <= ratio + .005) index = i;
    }
    return index;
  }

  void _jumpTo(Offset globalPosition) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final local = box.globalToLocal(globalPosition);
    final trackHeight = math.max(1, box.size.height - _trackInset * 2);
    final ratio = ((local.dy - _trackInset) / trackHeight).clamp(0.0, 1.0);
    final position = widget.controller.hasClients
        ? widget.controller.position
        : null;
    if (position != null) {
      final target = (ratio * position.maxScrollExtent).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      widget.controller.jumpTo(target);
    }
    final month = _monthIndexAt(ratio);
    if (month != _lastMonth) {
      _lastMonth = month;
      HapticFeedback.selectionClick();
    }
    setState(() {
      _dragRatio = ratio;
      _bubbleVisible = true;
    });
  }

  void _startScrubbing(DragDownDetails details) {
    _hideTimer?.cancel();
    _scrubbing = true;
    _lastMonth = -1;
    _jumpTo(details.globalPosition);
  }

  void _endScrubbing() {
    if (!_scrubbing) return;
    setState(() => _scrubbing = false);
    _hideTimer?.cancel();
    _hideTimer = Timer(LumemorMotion.readoutHold, () {
      if (mounted) setState(() => _bubbleVisible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ratio = _scrubbing
        ? _dragRatio
        : (_maxScroll > 0
              ? (_currentPixels / _maxScroll).clamp(0.0, 1.0)
              : 0.0);
    final monthIndex = _monthIndexAt(ratio);
    final bubbleLabel = monthIndex >= 0
        ? monthLabelFor(context, widget.months[monthIndex].month)
        : '';

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final trackHeight = math.max(1, height - _trackInset * 2);
        double yFor(double value) => _trackInset + value * trackHeight;
        final handleY = yFor(ratio);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragDown: _startScrubbing,
          onVerticalDragUpdate: (details) => _jumpTo(details.globalPosition),
          onVerticalDragEnd: (_) => _endScrubbing(),
          onVerticalDragCancel: _endScrubbing,
          child: SizedBox(
            width: LumemorMetrics.scrubberWidth,
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: _trackInset,
                  bottom: _trackInset,
                  right: 3,
                  child: Container(
                    width: LumemorMetrics.scrubberTrackWidth,
                    decoration: BoxDecoration(
                      color: colors.text.withValues(alpha: .09),
                      borderRadius: BorderRadius.circular(LumemorRadii.pill),
                    ),
                  ),
                ),
                for (var i = 0; i < _offsets.length; i++)
                  Positioned(
                    top: yFor(_ratioOf(i)),
                    right: 6,
                    child: Container(
                      width: LumemorMetrics.scrubberTickWidth,
                      height: 1,
                      color: colors.text.withValues(alpha: .20),
                    ),
                  ),
                AnimatedPositioned(
                  duration: _scrubbing ? Duration.zero : LumemorMotion.fast,
                  curve: Curves.easeOut,
                  top: handleY - LumemorMetrics.scrubberHandleHeight / 2,
                  right: 3,
                  child: Container(
                    width: LumemorMetrics.scrubberHandleWidth,
                    height: LumemorMetrics.scrubberHandleHeight,
                    decoration: BoxDecoration(
                      color: colors.accent,
                      borderRadius: BorderRadius.circular(LumemorRadii.pill),
                      boxShadow: [
                        BoxShadow(
                          color: colors.page.withValues(alpha: .70),
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: _scrubbing ? Duration.zero : LumemorMotion.fast,
                  curve: Curves.easeOut,
                  top: handleY - 11,
                  right: LumemorMetrics.scrubberBubbleGap + 4,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _bubbleVisible ? 1 : 0,
                      duration: LumemorMotion.fast,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.card,
                          border: Border.all(color: colors.border),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: LumemorShadows.bubble,
                        ),
                        child: Text(
                          bubbleLabel,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: LumemorType.bodyFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colors.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
