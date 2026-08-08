import 'package:app_ui/app_ui.dart';

/// {@template app_bar_default}
/// A default application app bar with a very light gray background
/// and a smaller title text style.
/// {@endtemplate}
class AppBarDefault extends StatelessWidget implements PreferredSizeWidget {
  /// {@macro app_bar_default}
  const AppBarDefault({
    required this.title,
    this.leading,
    this.actions,
    super.key,
  });

  /// The primary text displayed in the app bar.
  final String title;

  /// A widget to display before the title.
  final Widget? leading;

  /// Widgets to display in a row after the title.
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      leading: leading,
      actions: actions,
      title: Text(
        textAlign: TextAlign.start,
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      centerTitle: true,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
