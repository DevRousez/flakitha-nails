import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'features/studio_profile/presentation/screens/public_profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Supabase si está configurado
  await SupabaseConfig.loadConfig();
  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
      );
    } catch (e) {
      debugPrint('Error inicializando Supabase: $e');
    }
  }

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
