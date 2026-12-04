// The app's single source of design values.
//
// This file mirrors web/src/lib/theme/theme.css (the palette, the
// theme-dependent semantic roles, the radii, the motion durations and the
// shadows) and ui/mobile/mobile.css's medium layer (the shell's metrics).
// Every colour in the app comes from here: no other file may declare a
// colour literal, a Material palette entry, or a raw RGB value.
//
// The web's `color-mix(in srgb, a 70%, b)` runs in sRGB; `_mix` below is the
// same arithmetic on opaque colours. `color-mix` with a transparent arm (the
// border and soft-role mixes) becomes `withValues(alpha:)` at the same ratio,
// because the arm is alpha-black or alpha-cream over whatever is behind it.
//
// The web keeps its body on the platform's system stack. A bundled font is
// the mobile medium's deliberate departure: the app needs the same face on
// every host for deterministic golden tests, so Roboto (the neutral system
// face Flutter ships) is pinned for body copy beside Nunito for display.

import 'package:material_ui/material_ui.dart';

/// Layer 1: the raw brand palette, verbatim. Theme-independent.
abstract final class LumemorPalette {
  static const navy900 = Color(0xFF1B2A5B);
  static const navy700 = Color(0xFF2A3C75);
  static const blue800 = Color(0xFF164A96);
  static const blue700 = Color(0xFF1D5FBF);
  static const blue600 = Color(0xFF2F7DE1);
  static const blue300 = Color(0xFF9DC3FF);
  static const blue100 = Color(0xFFDCEBFF);
  static const blue900 = Color(0xFF1C4F9C);
  static const violet900 = Color(0xFF3F2B75);
  static const violet700 = Color(0xFF5B3FA0);
  static const violet300 = Color(0xFFC3B2F0);
  static const violet100 = Color(0xFFECE6F8);
  static const gold800 = Color(0xFF7A5A21);
  static const gold200 = Color(0xFFF7E7C8);
  static const sun = Color(0xFFF6C15B);
  static const gold600 = Color(0xFFC9974F);
  static const teal = Color(0xFF2E7D74);
  static const ember = Color(0xFFE8694A);
  static const paper = Color(0xFFFBF7F2);
  static const surface = Color(0xFFFFFFFF);
  static const night = Color(0xFF141A2E);
  static const nightSurface = Color(0xFF1B2238);
  static const textSecondary = Color(0xFF4A4438);
  static const muted = Color(0xFF78705F);
  static const creamText = Color(0xFFF5EFE2);

  /// An explicit absence of colour (the unselected capsule tab's ground).
  static const transparent = Color(0x00000000);

  /// The QR code's modules: true black, regardless of theme (§7.12's
  /// 2026-12-03 pin -- a pairing code is black on white in both faces; a
  /// tinted or translucent code is one a scanner may refuse).
  static const qrInk = Color(0xFF000000);
}

/// The launch composition's four tile fills (brand §5.1, mobile IA §7.21).
///
/// These are the identity ASSET's own colours, verbatim from
/// `web/static/brand/mark-on-light.svg` and `mark-on-dark.svg` -- the mark's
/// violet and the mark's gold, which is not the palette's gold-600. They are
/// deliberately not UI roles: the launch state consumes no control token,
/// and no control consumes these.
abstract final class LumemorMarkTiles {
  /// Light: Violet 900 / Violet 700 / the mark's gold / the mark's violet,
  /// in the composition's slot order (t1, t2, t3, t4).
  static const List<Color> light = [
    LumemorPalette.violet900, // #3F2B75
    LumemorPalette.violet700, // #5B3FA0
    Color(0xFFF5C518), // the mark's gold
    Color(0xFF7E63C4), // the mark's fourth cell
  ];

  /// Dark: Cream / Gold 200 / the same gold / Cream (the mark-on-dark set).
  static const List<Color> dark = [
    LumemorPalette.creamText, // #F5EFE2
    LumemorPalette.gold200, // #F7E7C8
    Color(0xFFF5C518),
    LumemorPalette.creamText,
  ];
}

/// Layer 2: the semantic roles, one instance per theme.
@immutable
class LumemorColors {
  const LumemorColors({
    required this.page,
    required this.card,
    required this.text,
    required this.textSoft,
    required this.textFaint,
    required this.accent,
    required this.accentStrong,
    required this.accentSoft,
    required this.accentSoftText,
    required this.accentOn,
    required this.link,
    required this.linkHover,
    required this.success,
    required this.danger,
    required this.dangerText,
    required this.notice,
    required this.star,
    required this.warning,
    required this.warningText,
    required this.border,
    required this.borderStrong,
    required this.scrim,
    required this.toast,
  });

  final Color page;
  final Color card;
  final Color text;
  final Color textSoft;
  final Color textFaint;
  final Color accent;
  final Color accentStrong;
  final Color accentSoft;
  final Color accentSoftText;
  final Color accentOn;
  final Color link;
  final Color linkHover;
  final Color success;
  final Color danger;
  final Color dangerText;
  final Color notice;
  final Color star;
  final Color warning;
  final Color warningText;
  final Color border;
  final Color borderStrong;

  /// The bottom sheet's dimmer: `night` at 48%.
  final Color scrim;

  /// The toast's ground: `night` at 94%.
  final Color toast;

  /// The photo-overlay ink. Media chrome is white in both themes (the
  /// sample's `rgb(255 255 255 / 0.92)`); this is the palette's white, not a
  /// new value.
  Color get mediaInk => LumemorPalette.surface;

  static final LumemorColors light = LumemorColors(
    page: LumemorPalette.paper,
    card: LumemorPalette.surface,
    text: LumemorPalette.navy900,
    textSoft: LumemorPalette.textSecondary,
    textFaint: LumemorPalette.muted,
    accent: LumemorPalette.violet700,
    accentStrong: LumemorPalette.violet900,
    accentSoft: LumemorPalette.violet100,
    accentSoftText: LumemorPalette.violet900,
    accentOn: LumemorPalette.surface,
    link: LumemorPalette.violet700,
    linkHover: LumemorPalette.violet900,
    success: LumemorPalette.teal,
    danger: LumemorPalette.ember,
    dangerText: _mix(LumemorPalette.ember, LumemorPalette.navy900, .70),
    notice: LumemorPalette.sun,
    star: LumemorPalette.gold600,
    warning: LumemorPalette.sun,
    warningText: _mix(LumemorPalette.gold600, LumemorPalette.navy900, .88),
    border: LumemorPalette.navy900.withValues(alpha: .14),
    borderStrong: LumemorPalette.navy900.withValues(alpha: .28),
    scrim: LumemorPalette.night.withValues(alpha: .48),
    toast: LumemorPalette.night.withValues(alpha: .94),
  );

  static final LumemorColors dark = LumemorColors(
    page: LumemorPalette.night,
    card: LumemorPalette.nightSurface,
    text: LumemorPalette.creamText,
    textSoft: LumemorPalette.creamText.withValues(alpha: .78),
    textFaint: LumemorPalette.creamText.withValues(alpha: .60),
    accent: LumemorPalette.violet300,
    accentStrong: _mix(LumemorPalette.violet300, LumemorPalette.surface, .82),
    accentSoft: LumemorPalette.violet300.withValues(alpha: .18),
    accentSoftText: LumemorPalette.violet300,
    accentOn: LumemorPalette.navy900,
    link: LumemorPalette.violet300,
    linkHover: _mix(LumemorPalette.violet300, LumemorPalette.surface, .82),
    success: LumemorPalette.teal,
    danger: LumemorPalette.ember,
    dangerText: LumemorPalette.ember,
    notice: LumemorPalette.sun,
    star: LumemorPalette.gold600,
    warning: LumemorPalette.sun,
    warningText: _mix(LumemorPalette.gold600, LumemorPalette.paper, .62),
    border: LumemorPalette.creamText.withValues(alpha: .16),
    borderStrong: LumemorPalette.creamText.withValues(alpha: .30),
    scrim: LumemorPalette.night.withValues(alpha: .48),
    toast: LumemorPalette.night.withValues(alpha: .94),
  );
}

/// `color-mix(in srgb, a weight, b)` over opaque colours.
Color _mix(Color a, Color b, double weight) => lumemorMix(a, b, weight);

/// The same mix, public for the surfaces that build a wash (the heat map's
/// water ground is `page` washed with the palette's blue-300).
Color lumemorMix(Color a, Color b, double weight) {
  final t = weight.clamp(0.0, 1.0);
  return Color.from(
    alpha: 1,
    red: a.r * t + b.r * (1 - t),
    green: a.g * t + b.g * (1 - t),
    blue: a.b * t + b.b * (1 - t),
  );
}

/// Radii (theme.css's `--radius-*` plus the mobile medium's 999 pills).
abstract final class LumemorRadii {
  static const double control = 12;
  static const double card = 16;
  static const double overlay = 20;
  static const double pill = 999;
}

/// Motion (theme.css's `--motion-*` and the mobile gestures).
abstract final class LumemorMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration sheet = Duration(milliseconds: 240);
  static const Duration readoutHold = Duration(seconds: 1);
  static const Duration longPress = Duration(milliseconds: 420);
  static const Duration toast = Duration(milliseconds: 2600);

  /// The memory player's slide (§7.16): one photo every four seconds, on the
  /// sample's 40ms ticker.
  static const Duration memorySlide = Duration(seconds: 4);
  static const Duration memoryTick = Duration(milliseconds: 40);
}

/// The shell's metrics, from ui/mobile/mobile.css and the mobile IA pins.
abstract final class LumemorMetrics {
  /// A control's minimum touch target.
  static const double tapTarget = 44;

  /// The capsule leaves the layout by this much (§7.2, 2026-11-27).
  static const double capsuleInset = 14;

  /// The capsule's distance from the safe-area edge (mobile.css's 6px).
  static const double capsuleEdge = 6;

  /// The home-indicator strip below the capsule (mobile.css's `.m-home`).
  static const double homeStrip = 14;

  /// The floating bar's height: 4px padding + a 50px tab.
  static const double capsuleHeight = 58;

  /// The glass recipe both bars share: 94% card over a 20px blur.
  static const double glassOpacity = .94;
  static const double glassBlur = 20;

  /// The top bar's height under the safe area.
  static const double topBarHeight = 44;

  /// The large title collapses after this much scroll.
  static const double collapseThreshold = 12;

  /// The photo wall: three square columns, a 2px seam, 2px edge padding. The
  /// count is the phone's; a wider container derives its own
  /// (`shell/adaptive.dart`'s `lumemorTileColumns`).
  static const int tileColumns = 3;
  static const double tileSeam = 2;
  static const double tileEdge = 2;

  /// The selection tile's retreat and ring.
  static const double selectedScale = .9;
  static const double selectedRing = 3;

  /// The scrubber (mobile.css + §7.3's 2026-11-30 pin).
  static const double scrubberWidth = 24;
  static const double scrubberTrackWidth = 2;
  static const double scrubberHandleWidth = 3;
  static const double scrubberHandleHeight = 26;
  static const double scrubberTickWidth = 6;
  static const double scrubberBubbleGap = 26;

  /// The sheet's ceiling.
  static const double sheetMaxHeight = .86;

  /// The naming layer's ceiling (§7.19): a tall sheet, never a full page.
  static const double namingSheetMaxHeight = .92;

  /// The end-of-scroll breathing room above the floating capsule: one
  /// screenful's worth of the sample's `h-24` plus the capsule itself.
  static const double contentBottomSpace = 104;

  /// The memories card (§7.3).
  static const double memoryCardWidth = 246;
  static const double memoryCardHeight = 148;
  static const double memoryCardGap = 10;

  /// The people surfaces (§7.6): the named person's circle, the naming
  /// dialog's face strip, and the unnamed row's avatar.
  static const double personCircle = 92;
  static const double faceStripCircle = 76;
  static const double rowAvatar = 44;

  /// A named-person cell's floor width; the grid's column count derives from
  /// the container (§7.17: no hard-coded columns, only a minimum).
  static const double peopleGridMinExtent = 118;
  static const double peopleGridGap = 12;
  static const double peopleCellHeight = 150;

  /// The tablet breakpoint (§7.17): a panel becomes a centred card from here,
  /// the tabs move to the top and the photo wall widens. A container fact,
  /// never a device one: a split view moves a tablet into the compact class.
  static const double tabletBreakpoint = 600;

  /// The wide breakpoint (§7.17): the two-pane surfaces and the viewer's info
  /// rail start here.
  static const double wideBreakpoint = 1024;

  /// The centred card's width (≥600's panel rule, §7.17).
  static const double panelWidth = 480;

  /// The centred card's ceiling: the sample's 78% of the screen.
  static const double panelMaxHeight = .78;

  /// The wide top tab strip (§7.17): a 56 tall glass band holding 38 tall
  /// pills, each tap target still the 44 of the phone.
  static const double tabStripHeight = 56;
  static const double tabStripItemHeight = 38;
  static const double tabStripItemPadding = 16;
  static const double tabStripGap = 4;
  static const double tabStripInset = 16;

  /// The wide two-pane's left column (the sample's `.t-list`).
  static const double paneListWidth = 340;

  /// The heat map's band inside the two-pane's narrow column: the phone's
  /// 42% of the viewport does not fit a 340 column, so the band is fixed.
  static const double paneHeatHeight = 220;

  /// The viewer's info rail on ≥1024 (the sample's `.t-info`, the web's shape).
  static const double viewerRailWidth = 360;

  /// A reading surface's ceiling on ≥600 (backup, settings).
  static const double readingPaneWidth = 640;

  /// The photo wall's columns on the wide side: six or seven, whichever the
  /// container clears at this extent per tile (§7.17: from the constraints).
  static const double wideTileMinExtent = 150;
  static const int compactTileColumns = 5;
  static const int wideTileColumnsMin = 6;
  static const int wideTileColumnsMax = 7;

  /// The album wall's covers: as many as fit at this minimum, never fewer
  /// than the phone's two. (A 1194-wide two-column grid would be 580px cards.)
  static const double albumGridMinExtent = 220;
  static const double albumGridInset = 16;
  static const double albumGridGap = 12;

  /// The state block on ≥600: the sample's 88 circle, and the sentence's
  /// ceiling of 34 characters at the 14px body size (~7.5px a character).
  /// Below 600 the block keeps the phone's 72 and its 300 ceiling.
  static const double stateCircle = 72;
  static const double stateBodyMaxWidth = 300;
  static const double stateCircleWide = 88;
  static const double stateBodyMaxWidthWide = 255;

  /// The viewer's gesture and chrome (§7.9): a horizontal drag has to cross
  /// 48px to change photo, the Live Photo progress line is 3px, and the two
  /// floating buttons sit on a 14% ink wash over an 8px blur (the sample's
  /// `.m-glass`), because they are the one place a control reads over a photo.
  static const double viewerSwipeThreshold = 48;
  static const double liveProgressHeight = 3;
  static const double viewerGlassBlur = 8;

  /// The viewer's chrome gradients: the top scrim fades down from 72% ink, the
  /// bottom one up from 78% (the sample's `.m-stageview__top`/`__bottom`).
  static const double viewerTopScrim = .72;
  static const double viewerBottomScrim = .78;

  /// A place row's four-up mosaic and the heat map's share of the viewport
  /// (§7.11): 48px of 2×2 covers, and the map band the sample gives 47%.
  static const double placeMosaicSize = 48;
  static const double placeMosaicGap = 2;
  static const double placesHeatHeight = .42;

  /// The memory player (§7.16): the segmented bar's one segment per photo
  /// (2.5px tall, 3px apart, 14px from the edge), the stage's three tap zones
  /// (1 : 1.2 : 1, the sample's own split), and the downward swipe the sample
  /// treats as a close (80px).
  static const double memorySegmentHeight = 2.5;
  static const double memorySegmentGap = 3;
  static const double memorySegmentInset = 14;
  static const double memoryCloseSwipe = 80;
}

/// Type: the web's display face plus the mobile body face (see the header).
abstract final class LumemorType {
  static const String displayFamily = 'Nunito';
  static const String bodyFamily = 'Roboto';

  /// 30 · 800, the tab page's large title.
  static const TextStyle largeTitle = TextStyle(
    fontFamily: displayFamily,
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.16,
    letterSpacing: -0.36,
  );

  /// 16 · 700, the compact title the top bar shows once content scrolls.
  static const TextStyle compactTitle = TextStyle(
    fontFamily: displayFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// 19 · 700, a sheet's panel title.
  static const TextStyle panelTitle = TextStyle(
    fontFamily: displayFamily,
    fontSize: 19,
    fontWeight: FontWeight.w700,
  );

  /// 17 · 700, a group heading.
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: displayFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  /// 15 · 600, the selection bar's words.
  static const TextStyle barAction = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  /// 12.5, an explanatory line.
  static const TextStyle caption = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12.5,
    height: 1.4,
  );

  /// 12 · 600, a day subsection.
  static const TextStyle dayLabel = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: .24,
  );

  /// 12 · 500, the month header's count.
  static const TextStyle monthCount = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  /// 11 · 500, an action capsule's label.
  static const TextStyle actionLabel = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
  );

  /// 10.5 · 600, a tab label.
  static const TextStyle tabLabel = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    letterSpacing: .1,
  );

  /// 16 · 700, the memory card's caption.
  static const TextStyle memoryTitle = TextStyle(
    fontFamily: displayFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// 12, the memory card's count line.
  static const TextStyle memoryMeta = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    height: 1.3,
  );
}

/// Shadows (theme.css's `--shadow-*` and the capsule's two-step drop).
abstract final class LumemorShadows {
  static final List<BoxShadow> card = [
    BoxShadow(
      color: LumemorPalette.navy900.withValues(alpha: .05),
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
    BoxShadow(
      color: LumemorPalette.navy900.withValues(alpha: .07),
      offset: const Offset(0, 2),
      blurRadius: 12,
    ),
  ];

  static final List<BoxShadow> overlay = [
    BoxShadow(
      color: LumemorPalette.night.withValues(alpha: .18),
      offset: const Offset(0, 12),
      blurRadius: 40,
    ),
    BoxShadow(
      color: LumemorPalette.night.withValues(alpha: .12),
      offset: const Offset(0, 2),
      blurRadius: 8,
    ),
  ];

  static final List<BoxShadow> capsule = [
    BoxShadow(
      color: LumemorPalette.night.withValues(alpha: .26),
      offset: const Offset(0, 12),
      blurRadius: 30,
      spreadRadius: -10,
    ),
    BoxShadow(
      color: LumemorPalette.night.withValues(alpha: .08),
      offset: const Offset(0, 2),
      blurRadius: 6,
    ),
  ];

  static final List<BoxShadow> bubble = card;

  /// The row switch's knob (mobile.css's `.m-switch::after`).
  static final List<BoxShadow> switchKnob = [
    BoxShadow(
      color: LumemorPalette.night.withValues(alpha: .25),
      offset: const Offset(0, 2),
      blurRadius: 4,
    ),
  ];
}

extension LumemorColorsContext on BuildContext {
  LumemorColors get colors => Theme.of(this).brightness == Brightness.dark
      ? LumemorColors.dark
      : LumemorColors.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
