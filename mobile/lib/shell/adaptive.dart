import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// The three container classes of §7.17. They are a fact about the container
/// the app was given -- a split view, Stage Manager and a resized window all
/// move between them -- and never a fact about the device.
enum LumemorSizeClass {
  /// < 600: the phone. The bottom capsule, three columns, sheets.
  phone,

  /// 600-1023: a compact tablet. The top tab strip, five columns, cards.
  compact,

  /// >= 1024: a wide tablet. The two-pane surfaces and the viewer's rail.
  wide,
}

/// The width class and what follows from it. One place answers "which
/// container is this?", so no surface writes its own `if (iPad)`.
@immutable
class LumemorLayout {
  const LumemorLayout(this.sizeClass);

  factory LumemorLayout.ofWidth(double width) => LumemorLayout(_classOf(width));

  /// The class of the WINDOW, not of an arbitrary ancestor box: every caller
  /// today is a full-width page (hence the name). A surface inside a narrower
  /// column must derive its own geometry from its constraints instead
  /// (`LayoutBuilder`, then [ofWidth] / `lumemorTileColumns`) -- the two-pane
  /// detail column does exactly that, and a grid inside a pane counts its own
  /// width, not the screen's.
  factory LumemorLayout.ofWindow(BuildContext context) =>
      LumemorLayout.ofWidth(MediaQuery.sizeOf(context).width);

  /// Deprecated alias of [ofWindow], kept while the call sites move: the old
  /// name claimed "this widget's container", which was never true.
  factory LumemorLayout.of(BuildContext context) =>
      LumemorLayout.ofWindow(context);

  final LumemorSizeClass sizeClass;

  static LumemorSizeClass _classOf(double width) {
    if (width < LumemorMetrics.tabletBreakpoint) return LumemorSizeClass.phone;
    if (width < LumemorMetrics.wideBreakpoint) return LumemorSizeClass.compact;
    return LumemorSizeClass.wide;
  }

  bool get isPhone => sizeClass == LumemorSizeClass.phone;

  /// 600 and up: the tabs are at the top, a panel is a card, a reading
  /// surface is capped, an empty block grows its circle.
  bool get isTablet => sizeClass != LumemorSizeClass.phone;

  /// 1024 and up: album / people / places split into two panes, and the
  /// viewer's info becomes a right rail.
  bool get isWide => sizeClass == LumemorSizeClass.wide;

  /// Navigation: the bottom capsule belongs to the phone (the thumb reaches
  /// it); on a tablet the tabs sit at the top, under the fingers and the
  /// pointer alike (§7.17).
  bool get tabsOnTop => isTablet;

  /// A panel drawn over the page: a bottom sheet on the phone, a centred
  /// card from 600 up (§7.17's panel row).
  bool get panelsAreCards => isTablet;
}

/// The photo wall's column count, from the constraints alone -- a constant
/// like "3 columns" for a 390 screen is a bug by §7.17's second discipline.
///
/// Three on the phone, five on a compact tablet, and six or seven once the
/// container clears [LumemorMetrics.wideTileMinExtent] a tile.
int lumemorTileColumns(double crossAxisExtent) {
  return switch (LumemorLayout.ofWidth(crossAxisExtent).sizeClass) {
    LumemorSizeClass.phone => LumemorMetrics.tileColumns,
    LumemorSizeClass.compact => LumemorMetrics.compactTileColumns,
    LumemorSizeClass.wide =>
      (crossAxisExtent /
              (LumemorMetrics.wideTileMinExtent + LumemorMetrics.tileSeam * 2))
          .floor()
          .clamp(
            LumemorMetrics.wideTileColumnsMin,
            LumemorMetrics.wideTileColumnsMax,
          ),
  };
}

/// The album wall's cover count: as many cells as the container fits at
/// [LumemorMetrics.albumGridMinExtent], never fewer than the phone's two. The
/// two-column phone grid and every wider one come from the same sentence.
int lumemorAlbumColumns(double crossAxisExtent) {
  final usable =
      crossAxisExtent -
      LumemorMetrics.albumGridInset * 2 +
      LumemorMetrics.albumGridGap;
  final columns =
      (usable /
              (LumemorMetrics.albumGridMinExtent + LumemorMetrics.albumGridGap))
          .floor();
  return columns < 2 ? 2 : columns;
}
