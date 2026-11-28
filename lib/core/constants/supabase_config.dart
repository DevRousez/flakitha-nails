import 'package:shared_preferences/shared_preferences.dart';

class SupabaseConfig {
  static const String _urlKey = 'flakitha_supabase_url';
  static const String _anonKeyKey = 'flakitha_supabase_anon_key';

  // Configuración por defecto (el usuario puede actualizarla desde el panel o aquí)
  static String url = '';
  static String anonKey = '';

  static bool get isConfigured =>
      url.trim().isNotEmpty && anonKey.trim().isNotEmpty;

  static Future<void> loadConfig() async {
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
