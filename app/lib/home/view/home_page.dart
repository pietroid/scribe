import 'package:app_ui/app_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scribe/app/app.dart';
import 'package:scribe/home/view/widgets/home_empty_state.dart';
import 'package:scribe/l10n/l10n.dart';

/// {@template home_page}
/// A sample home page that displays a centered "Hello World" message.
/// {@endtemplate}
class HomePage extends StatelessWidget {
  /// {@macro home_page}
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeEmptyState();
  }
}
