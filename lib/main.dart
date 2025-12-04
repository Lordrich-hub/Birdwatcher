import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'screens/bird_list_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/account_screen.dart';
import 'screens/privacy_security_screen.dart';
import 'screens/language_screen.dart';
import 'screens/help_screen.dart';
import 'screens/about_screen.dart';
import 'providers/user_profile_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // If Firebase config isn't present (e.g., no google-services), continue gracefully.
  }
  final profile = UserProfileProvider();
  profile.load();
  runApp(ChangeNotifierProvider(
    create: (_) => profile,
    child: const BirdWatcherApp(),
  ));
}

class BirdWatcherApp extends StatelessWidget {
  const BirdWatcherApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final baseColorScheme = ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Bird Watcher',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: baseColorScheme.copyWith(
          surface: const Color(0xFFFFFFFF),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAF9),
        fontFamily: 'SF Pro',
        appBarTheme: AppBarTheme(
          backgroundColor: baseColorScheme.primaryContainer,
          foregroundColor: baseColorScheme.onPrimaryContainer,
          elevation: 1,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: baseColorScheme.onPrimaryContainer,
            fontFamily: 'SF Pro',
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: const Color(0xFFFFFFFF),
          shadowColor: Colors.black12,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(fontSize: 14),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const BirdListScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/account': (context) => const AccountScreen(),
        '/privacy': (context) => const PrivacySecurityScreen(),
        '/language': (context) => const LanguageScreen(),
        '/help': (context) => const HelpScreen(),
        '/about': (context) => const AboutScreen(),
      },
    );
  }
}
