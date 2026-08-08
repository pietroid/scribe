import 'package:app_ui/app_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// {@template app_theme}
/// Composes [ThemeData] with [ColorScheme.fromSeed] and custom
/// [ThemeExtension]s for light and dark variants.
/// {@endtemplate}
class AppTheme {
  /// The light [ThemeData].
  static ThemeData get light {
    const appColors = AppColors(
      textFieldBackground: Color(0xFFE7E6DC),
      cursorColor: Color(0xFF1C1C1C),
    );
    final baseTheme = ThemeData.light();

    final rubikTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      baseTheme.textTheme,
    );
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFD6D5CD),
        primary: const Color(0xFFD6D5CD),
        surface: const Color(0xFFF3F2EA),
        outline: const Color(0xFF000000),
      ),
      textTheme: rubikTextTheme,
      extensions: const [appColors, AppSpacing(), AppTextStyles()],
    );
  }
}
