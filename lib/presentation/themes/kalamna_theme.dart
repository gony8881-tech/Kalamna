import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';

/// نظام الألوان والسمات المركزي لتطبيق كلامنا المستوحى من علم السودان
abstract final class KalamnaTheme {
  static const Color sudanGreen = Color(SudanColors.greenHex);
  static const Color sudanGreenLight = Color(SudanColors.greenLightHex);
  static const Color sudanRed = Color(SudanColors.redHex);
  static const Color sudanWhite = Color(SudanColors.whiteHex);
  static const Color sudanBlack = Color(SudanColors.blackHex);

  static ThemeData lightTheme() {
    const colorScheme = ColorScheme.light(
      primary: sudanGreen,
      onPrimary: sudanWhite,
      secondary: sudanRed,
      onSecondary: sudanWhite,
      surface: sudanWhite,
      onSurface: sudanBlack,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(SudanColors.softSurfaceHex),
      fontFamily: 'NotoSansArabic',
      fontFamilyFallback: const ['Roboto', 'sans-serif'],
      appBarTheme: const AppBarTheme(
        backgroundColor: sudanWhite,
        foregroundColor: sudanBlack,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: sudanWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(SudanColors.borderLightHex)),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    const colorScheme = ColorScheme.dark(
      // استخدام درجة خضراء عالية التباين للنصوص والأيقونات على الخلفيات الداكنة (WCAG AA/AAA)
      primary: sudanGreenLight,
      onPrimary: sudanBlack,
      secondary: sudanRed,
      onSecondary: sudanWhite,
      surface: Color(SudanColors.darkSurfaceHex),
      onSurface: sudanWhite,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: sudanBlack,
      fontFamily: 'NotoSansArabic',
      fontFamilyFallback: const ['Roboto', 'sans-serif'],
      appBarTheme: const AppBarTheme(
        backgroundColor: sudanBlack,
        foregroundColor: sudanWhite,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: const Color(SudanColors.darkSurfaceHex),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(SudanColors.borderDarkHex)),
        ),
      ),
    );
  }
}
