import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfileProvider extends ChangeNotifier {
  String displayName = 'Antonella Fafa';
  String email = 'amogbosifafa@gmail.com';
  String? avatarPath;
  String languageCode = 'en';
  bool shareLocation = false;
  bool analyticsEnabled = true;
  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      displayName = prefs.getString('displayName') ?? displayName;
      email = prefs.getString('email') ?? email;
      avatarPath = prefs.getString('avatarPath');
      languageCode = prefs.getString('languageCode') ?? languageCode;
      shareLocation = prefs.getBool('shareLocation') ?? shareLocation;
      analyticsEnabled = prefs.getBool('analyticsEnabled') ?? analyticsEnabled;
      _loaded = true;
      notifyListeners();
    } catch (_) {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> _persist(void Function() mutate) async {
    mutate();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('displayName', displayName);
      await prefs.setString('email', email);
      if (avatarPath != null) await prefs.setString('avatarPath', avatarPath!);
      await prefs.setString('languageCode', languageCode);
      await prefs.setBool('shareLocation', shareLocation);
      await prefs.setBool('analyticsEnabled', analyticsEnabled);
    } catch (_) {}
  }

  Future<void> setAvatar(String? path) async =>
      _persist(() => avatarPath = path);
  Future<void> setDisplayName(String v) async =>
      _persist(() => displayName = v);
  Future<void> setEmail(String v) async => _persist(() => email = v);
  Future<void> setLanguage(String code) async =>
      _persist(() => languageCode = code);
  Future<void> setShareLocation(bool v) async =>
      _persist(() => shareLocation = v);
  Future<void> setAnalyticsEnabled(bool v) async =>
      _persist(() => analyticsEnabled = v);
}
