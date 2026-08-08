import 'package:app_ui/app_ui.dart';

/// {@template app_colors}
/// Custom color tokens beyond Material's [ColorScheme].
///
/// Provides semantic colors for success, warning, and info states
/// along with their on-color variants.
/// {@endtemplate}
class AppColors extends ThemeExtension<AppColors> {
  /// {@macro app_colors}
  const AppColors({
    required this.textFieldBackground,
    required this.cursorColor,
  });

  /// Background color used by the default app bar.
  final Color textFieldBackground;

  /// Color used for the cursor in text fields.
  final Color cursorColor;

  @override
  AppColors copyWith({
    Color? textFieldBackground,
    Color? cursorColor,
  }) {
    return AppColors(
      textFieldBackground: textFieldBackground ?? this.textFieldBackground,
      cursorColor: cursorColor ?? this.cursorColor,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      textFieldBackground: Color.lerp(
        textFieldBackground,
        other.textFieldBackground,
        t,
      )!,
      cursorColor: Color.lerp(
        cursorColor,
        other.cursorColor,
        t,
      )!,
    );
  }
}
