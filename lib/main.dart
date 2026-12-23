import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'l10n/app_lang.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_service.dart';
import 'services/weather_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://tsuvznzozqcbpozdyloh.supabase.co',
    anonKey: 'sb_publishable_qVfnBtV_dbSkfp4MU-xhZA_7Qy1eZDc',
  );
  
  await AppLang.load();
  await WeatherService.loadCity();

  _wakeServer(); // not awaited, so the app opens without waiting for it
  runApp(const AgriSmartApp());
}

/// A free server sleeps when idle; this starts it before it is needed.
Future<void> _wakeServer() async {
  try {
    await http.get(Uri.parse('${ApiService.baseUrl}/health'));
  } catch (_) {}
}

class AgriSmartApp extends StatelessWidget {
  const AgriSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriSmart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
        useMaterial3: true,
      ),
      // Supabase restores the saved session on startup, so signed-in users skip login.
      builder: (context, child) => LangScope(
        notifier: AppLang.urdu,
        child: Builder(builder: (context) {
          AppLang.watch(context);
          return Directionality(
            textDirection:
                AppLang.isUrdu ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          );
        }),
      ),
      home: Supabase.instance.client.auth.currentSession != null
          ? const HomeScreen()
          : const LoginScreen(),
    );
  }
}