// Import Flutter's material design widgets library
import 'package:flutter/material.dart';

// Import Firebase Core for backend database connectivity
import 'package:firebase_core/firebase_core.dart';

// Import Provider package for state management across the app
import 'package:provider/provider.dart';

// Import all screen widgets that the app will navigate between
import 'screens/bird_list_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/account_screen.dart';
import 'screens/privacy_security_screen.dart';
import 'screens/language_screen.dart';
import 'screens/help_screen.dart';
import 'screens/about_screen.dart';

// Import the user profile provider for managing user state
import 'providers/user_profile_provider.dart';

/// Main entry point of the application
/// This function runs first when the app starts
Future<void> main() async {
  // Ensure Flutter framework is initialized before running async operations
  // This is required before calling any async methods like Firebase.initializeApp()
  WidgetsFlutterBinding.ensureInitialized();

  // Try to initialize Firebase - wrap in try/catch for graceful error handling
  try {
    // Initialize Firebase connection to Firestore database
    // This connects the app to the Firebase project: bird-watcher-5477f
    await Firebase.initializeApp();
  } catch (_) {
    // If Firebase config isn't present (e.g., no google-services.json file),
    // continue running the app gracefully without crashing
    // This allows the app to work even without Firebase setup
  }

  // Create an instance of UserProfileProvider to manage user profile state
  // This will hold user data like name, email, preferences throughout the app
  final profile = UserProfileProvider();

  // Load saved user profile data from device storage (SharedPreferences)
  // This retrieves previously saved user settings when app restarts
  profile.load();

  // Start the Flutter app and wrap it with ChangeNotifierProvider
  // Provider makes the user profile available to all widgets in the app
  runApp(ChangeNotifierProvider(
    // create callback provides the profile instance to all child widgets
    create: (_) => profile,
    // BirdWatcherApp is the root widget of the entire application
    child: const BirdWatcherApp(),
  ));
}

/// Root widget of the Bird Watcher application
/// This is a StatelessWidget because the app theme and routes don't change
class BirdWatcherApp extends StatelessWidget {
  // Constructor with optional key parameter for widget identification
  const BirdWatcherApp({Key? key}) : super(key: key);

  /// Build method constructs the widget tree for the entire app
  @override
  Widget build(BuildContext context) {
    // Create a color scheme based on teal as the seed color
    // This generates a harmonious set of colors for the entire app
    final baseColorScheme = ColorScheme.fromSeed(
      seedColor: Colors.teal, // Primary brand color for the app
      brightness: Brightness.light, // Use light theme (not dark mode)
    );

    // MaterialApp is the root widget that provides navigation, theme, etc.
    return MaterialApp(
      // App title shown in task switcher on Android/iOS
      title: 'Bird Watcher',

      // Hide the debug banner in top-right corner during development
      debugShowCheckedModeBanner: false,

      // Define the app's visual theme using Material Design 3
      theme: ThemeData(
        // Enable Material Design 3 for modern UI components
        useMaterial3: true,

        // Apply the teal-based color scheme to the entire app
        colorScheme: baseColorScheme.copyWith(
          // Override surface color to pure white for cards and backgrounds
          surface: const Color(0xFFFFFFFF),
        ),

        // Background color for Scaffold widgets (main screen background)
        scaffoldBackgroundColor:
            const Color(0xFFF8FAF9), // Very light teal-grey

        // Use SF Pro font family throughout the app (iOS-style font)
        fontFamily: 'SF Pro',

        // Customize the AppBar theme for all screens
        appBarTheme: AppBarTheme(
          // AppBar background uses the primary container color from color scheme
          backgroundColor: baseColorScheme.primaryContainer,
          // Text and icons use contrasting color for readability
          foregroundColor: baseColorScheme.onPrimaryContainer,
          // Slight shadow elevation for depth
          elevation: 1,
          // Don't center the title (align to left, typical in Material Design)
          centerTitle: false,
          // Style for the AppBar title text
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700, // Bold weight
            color: baseColorScheme.onPrimaryContainer,
            fontFamily: 'SF Pro',
          ),
        ),

        // Customize Card widget appearance throughout the app
        cardTheme: CardThemeData(
          // Shadow depth for cards (Material Design elevation)
          elevation: 3,
          // Rounded corners for modern look
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16), // 16px radius
          ),
          // Card background color
          color: const Color(0xFFFFFFFF), // Pure white
          // Subtle shadow color for depth perception
          shadowColor: Colors.black12,
        ),

        // Define text styles used throughout the app
        textTheme: const TextTheme(
          // Large titles (e.g., screen headings)
          titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          // Medium titles (e.g., card titles)
          titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          // Body text (e.g., descriptions)
          bodyMedium: TextStyle(fontSize: 14),
        ),
      ),

      // Set the initial route when app starts
      // '/' means the app opens to BirdListScreen by default
      initialRoute: '/',

      // Define all named routes for navigation throughout the app
      // Each route maps a string path to a screen widget
      routes: {
        '/': (context) => const BirdListScreen(), // Home screen - bird list
        '/settings': (context) => const SettingsScreen(), // Settings page
        '/account': (context) => const AccountScreen(), // User account page
        '/privacy': (context) =>
            const PrivacySecurityScreen(), // Privacy settings
        '/language': (context) => const LanguageScreen(), // Language selection
        '/help': (context) => const HelpScreen(), // Help & FAQ
        '/about': (context) => const AboutScreen(), // About the app
      },
    );
  }
}
