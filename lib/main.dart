import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/studio_profile/presentation/screens/public_profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: FlakithaNailsApp(),
    ),
  );
}

class FlakithaNailsApp extends StatelessWidget {
  const FlakithaNailsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flakitha Nails',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const PublicProfileScreen(),
    );
  }
}
