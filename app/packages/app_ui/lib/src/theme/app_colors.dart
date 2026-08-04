import 'package:app_ui/app_ui.dart';

/// {@template app_colors}
/// Custom color tokens beyond Material's [ColorScheme].
///
/// Provides semantic colors for success, warning, and info states
/// along with their on-color variants.
/// {@endtemplate}
class AppColors extends ThemeExtension<AppColors> {
  /// {@macro app_colors}
  const AppColors();

  @override
  AppColors copyWith() {
    return const AppColors();
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return const AppColors();
  }
}
