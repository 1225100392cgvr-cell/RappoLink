import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_state.dart';
import 'supabase_config.dart';
import 'theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var conSupabase = false;
  if (SupabaseConfig.configurado) {
    try {
      await Supabase.initialize(
          url: SupabaseConfig.url, publishableKey: SupabaseConfig.anonKey);
      conSupabase = true;
    } catch (e) {
      debugPrint('Supabase no disponible, se usa el modo sin conexión: $e');
    }
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(conSupabase: conSupabase),
      child: const RappoLinkApp(),
    ),
  );
}

class RappoLinkApp extends StatelessWidget {
  const RappoLinkApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'RappoLink',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const SplashScreen(),
      );
}
