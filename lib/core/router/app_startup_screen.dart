import 'package:flutter/material.dart';

/// Neutral bootstrap screen shown while app startup (auth/storage) is not ready.
///
/// Avoids flashing onboarding carousel before redirect resolves (#382).
class AppStartupScreen extends StatelessWidget {
  const AppStartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Center(
        child: CircularProgressIndicator(color: theme.colorScheme.primary),
      ),
    );
  }
}
