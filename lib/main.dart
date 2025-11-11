import 'package:flutter/material.dart';
import 'screens/bird_list_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/account_screen.dart';

void main() {
  runApp(const BirdWatcherApp());
}

class BirdWatcherApp extends StatelessWidget {
  const BirdWatcherApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bird Watcher',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF2C2C2C),
        fontFamily: 'SF Pro',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const BirdListScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/account': (context) => const AccountScreen(),
      },
    );
  }
}
