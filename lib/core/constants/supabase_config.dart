import 'package:shared_preferences/shared_preferences.dart';

class SupabaseConfig {
  static const String _urlKey = 'flakitha_supabase_url';
  static const String _anonKeyKey = 'flakitha_supabase_anon_key';

  // 1. Variables de entorno inyectadas al compilar con String.fromEnvironment
  // (Ej: flutter build web --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...)
  static const String envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  // Valores activos en runtime (con credenciales provistas del proyecto)
  static String url = envUrl.isNotEmpty
      ? envUrl
      : 'https://ljybqhmdycngepwlzsed.supabase.co';
  static String anonKey = envAnonKey.isNotEmpty
      ? envAnonKey
      : 'sb_publishable_usmNFzrYinLKfyh9mnwN6Q_I8uw9MXG';

  static bool get isConfigured =>
      url.trim().isNotEmpty && anonKey.trim().isNotEmpty;

  static Future<void> loadConfig() async {
    // Si ya vienen provistas por variables de entorno (--dart-define), las usamos prioritariamente
    if (envUrl.isNotEmpty && envAnonKey.isNotEmpty) {
      url = envUrl;
      anonKey = envAnonKey;
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(_urlKey);
      final savedKey = prefs.getString(_anonKeyKey);

      if (savedUrl != null && savedUrl.isNotEmpty) {
        url = savedUrl;
      }
      if (savedKey != null && savedKey.isNotEmpty) {
        anonKey = savedKey;
      }
    } catch (_) {}
  }

  static Future<void> saveConfig(String newUrl, String newKey) async {
    url = newUrl.trim();
    anonKey = newKey.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_urlKey, url);
      await prefs.setString(_anonKeyKey, anonKey);
    } catch (_) {}
  }
}
