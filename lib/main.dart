import 'package:flutter/material.dart';
import 'screens/notes_list_screen.dart';
import 'services/secure_notes_storage.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SecureNotesApp());
}

class SecureNotesApp extends StatelessWidget {
  const SecureNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Progree Secure Notes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: const _AppStartup(),
    );
  }
}

/// Waits for the encrypted Hive box to finish initializing (generating
/// or retrieving the AES key from secure storage, then opening the box)
/// before showing the actual notes UI.
class _AppStartup extends StatelessWidget {
  const _AppStartup();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: SecureNotesStorage.init(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 40, color: AppColors.gold),
                  SizedBox(height: 16),
                  CircularProgressIndicator(color: AppColors.gold),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to initialize secure storage:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ),
            ),
          );
        }

        return const NotesListScreen();
      },
    );
  }
}
