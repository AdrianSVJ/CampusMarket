import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/config/repository_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.hasSupabase) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
  }
  runApp(
    ProviderScope(
      overrides: [
        if (AppConfig.hasSupabase)
          configuredSupabaseProvider.overrideWithValue(
            Supabase.instance.client,
          ),
      ],
      child: const CampusMarketApp(),
    ),
  );
}
