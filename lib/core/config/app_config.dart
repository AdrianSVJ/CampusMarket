import 'package:flutter/foundation.dart' show kIsWeb;

abstract final class AppConfig {
  static String get authRedirectUrl => kIsWeb
      ? Uri.base.resolve('.').toString()
      : 'com.campusmarket.campusmarket://auth-callback';
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get hasSupabase {
    if (supabaseUrl.isEmpty && supabasePublishableKey.isEmpty) return false;
    final uri = Uri.tryParse(supabaseUrl);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        !supabasePublishableKey.startsWith('sb_publishable_') ||
        supabasePublishableKey == 'sb_publishable_EXAMPLE') {
      throw const FormatException(
        'Revisa la URL HTTPS y la clave publicable de Supabase.',
      );
    }
    return true;
  }
}
