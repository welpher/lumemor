import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// The Material theme consumes the token layer; it never invents a colour.
///
/// The app builds almost every surface itself, so this is mostly the fallback
/// for Material-owned chrome (sheets, snacks, selection affordances) plus the
/// text scale the custom widgets reference.
abstract final class LumemorTheme {
  static ThemeData light() => _build(Brightness.light, LumemorColors.light);

  static ThemeData dark() => _build(Brightness.dark, LumemorColors.dark);

  static ThemeData _build(Brightness brightness, LumemorColors colors) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.accentOn,
      secondary: colors.accentSoft,
      onSecondary: colors.accentSoftText,
      error: colors.danger,
      onError: colors.accentOn,
      surface: colors.card,
      onSurface: colors.text,
      surfaceContainerHighest: colors.accentSoft,
      outline: colors.border,
      outlineVariant: colors.border,
      shadow: LumemorPalette.night,
      scrim: colors.scrim,
    );

    final body = TextStyle(
      fontFamily: LumemorType.bodyFamily,
      color: colors.text,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.page,
      canvasColor: colors.page,
      cardColor: colors.card,
      dividerColor: colors.border,
      disabledColor: colors.textFaint,
      focusColor: colors.accentSoft,
      hoverColor: colors.accentSoft,
      highlightColor: colors.accentSoft,
      splashFactory: NoSplash.splashFactory,
      fontFamily: LumemorType.bodyFamily,
      textTheme: TextTheme(
        displayLarge: LumemorType.largeTitle.copyWith(color: colors.text),
        titleLarge: LumemorType.panelTitle.copyWith(color: colors.text),
        titleMedium: LumemorType.compactTitle.copyWith(color: colors.text),
        titleSmall: LumemorType.sectionTitle.copyWith(color: colors.text),
        bodyLarge: body.copyWith(fontSize: 16, height: 1.5),
        bodyMedium: body.copyWith(fontSize: 14, height: 1.45),
        bodySmall: LumemorType.caption.copyWith(color: colors.textSoft),
        labelLarge: LumemorType.barAction.copyWith(color: colors.text),
        labelMedium: LumemorType.actionLabel.copyWith(color: colors.textSoft),
        labelSmall: LumemorType.tabLabel.copyWith(color: colors.textFaint),
      ),
      iconTheme: IconThemeData(color: colors.text, size: 24),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.toast,
        contentTextStyle: TextStyle(
          fontFamily: LumemorType.bodyFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: LumemorPalette.creamText,
        ),
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(LumemorRadii.pill)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.card,
        modalBackgroundColor: colors.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(LumemorRadii.overlay),
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
