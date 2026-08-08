import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

/// {@template home_empty_state}
/// A widget that displays an empty state for the home page.
/// {@endtemplate}
class HomeEmptyState extends StatelessWidget {
  const HomeEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Scribe',
              style: Theme.of(
                context,
              ).textTheme.headlineLarge?.copyWith(letterSpacing: -1),
            ),
            SizedBox(height: appSpacing.xlg),
            SizedBox(
              width: 400,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Qual primeiro assunto que você deseja estudar?',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: appSpacing.sm),
                  AppTextField(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
