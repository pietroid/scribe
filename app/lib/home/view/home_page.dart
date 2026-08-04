import 'package:app_ui/app_ui.dart';
import 'package:atomico_studio_template/app/app.dart';
import 'package:atomico_studio_template/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// {@template home_page}
/// A sample home page that displays a centered "Hello World" message.
/// {@endtemplate}
class HomePage extends StatelessWidget {
  /// {@macro home_page}
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(l10n.homeAppBarTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.homeLogoutButtonTooltip,
            onPressed: () => context.read<AppBloc>().add(
              const AppLogoutRequested(),
            ),
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Hello World',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
