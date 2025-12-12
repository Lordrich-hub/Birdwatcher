/// Import Flutter foundation for ChangeNotifier
/// ChangeNotifier is the base class for state management with Provider
import 'package:flutter/material.dart';

/// Import SharedPreferences for persistent local storage
/// Stores user settings on device even after app closes
import 'package:shared_preferences/shared_preferences.dart';

/// UserProfileProvider manages user profile state across the app
/// 
/// Why ChangeNotifier?
/// - Provides notifyListeners() to tell widgets when data changes
/// - Works with Provider package for reactive UI updates
/// - Widgets wrapped in Consumer automatically rebuild when notified
/// 
/// Why this architecture?
/// - Centralized state: All profile data in one place
/// - Persistent: Saves to SharedPreferences (survives app restarts)
/// - Reactive: UI updates automatically when data changes
/// - No prop drilling: Any widget can access via Provider.of or Consumer
class UserProfileProvider extends ChangeNotifier {
  /// User's display name shown in UI
  /// Default value used if no saved preference exists
  String displayName = 'Antonella Fafa';

  /// User's email address
  String email = 'amogbosifafa@gmail.com';

  /// Optional path to user's avatar image
  /// Nullable - user may not have set an avatar
  String? avatarPath;

  /// Language code for internationalization (e.g., 'en', 'es', 'fr')
  String languageCode = 'en';

  /// Whether to share user's location with the app
  bool shareLocation = false;

  /// Whether analytics tracking is enabled
  bool analyticsEnabled = true;

  /// Internal flag tracking whether SharedPreferences has been loaded
  /// Prevents using stale data before load() completes
  bool _loaded = false;

  /// Public getter to check if preferences have been loaded
  /// Useful for showing loading state in UI
  bool get isLoaded => _loaded;

  /// Loads user preferences from SharedPreferences
  /// 
  /// Call this once during app initialization (in main.dart)
  /// If load fails, uses default values defined above
  /// 
  /// Process:
  /// 1. Get SharedPreferences instance
  /// 2. Read each preference (or use default if missing)
  /// 3. Set _loaded flag to true
  /// 4. Notify listeners to update UI
  Future<void> load() async {
    try {
      // Get singleton SharedPreferences instance
      final prefs = await SharedPreferences.getInstance();

      // Load each field from storage (or keep default if not found)
      displayName = prefs.getString('displayName') ?? displayName;
      email = prefs.getString('email') ?? email;
      avatarPath = prefs.getString('avatarPath'); // May be null
      languageCode = prefs.getString('languageCode') ?? languageCode;
      shareLocation = prefs.getBool('shareLocation') ?? shareLocation;
      analyticsEnabled = prefs.getBool('analyticsEnabled') ?? analyticsEnabled;

      // Mark as loaded successfully
      _loaded = true;

      // Notify all listening widgets to rebuild with new data
      notifyListeners();
    } catch (_) {
      // If loading fails (e.g., storage error), still mark as loaded
      // This prevents infinite loading state
      _loaded = true;
      notifyListeners();
    }
  }

  /// Private helper method to update state and persist to SharedPreferences
  /// 
  /// This DRY (Don't Repeat Yourself) pattern is used by all setter methods
  /// Ensures state updates always trigger both:
  /// 1. UI notification (notifyListeners)
  /// 2. Persistent storage (SharedPreferences)
  /// 
  /// Parameters:
  /// - mutate: A function that updates the state variable
  /// 
  /// Process:
  /// 1. Call mutate() to update the in-memory state
  /// 2. Notify listeners immediately (UI updates right away)
  /// 3. Save all fields to SharedPreferences (persists changes)
  Future<void> _persist(void Function() mutate) async {
    // Step 1: Update the state variable
    mutate();

    // Step 2: Notify widgets immediately (optimistic update)
    notifyListeners();

    // Step 3: Save to persistent storage
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save all fields (entire profile saved on each change for simplicity)
      await prefs.setString('displayName', displayName);
      await prefs.setString('email', email);
      if (avatarPath != null) await prefs.setString('avatarPath', avatarPath!);
      await prefs.setString('languageCode', languageCode);
      await prefs.setBool('shareLocation', shareLocation);
      await prefs.setBool('analyticsEnabled', analyticsEnabled);
    } catch (_) {
      // Silently fail if storage fails
      // State is still updated in memory, just not persisted
    }
  }

  // ============ PUBLIC SETTER METHODS ============
  // Each method uses _persist() helper to update state and save to storage

  /// Updates user's avatar image path
  Future<void> setAvatar(String? path) async =>
      _persist(() => avatarPath = path);

  /// Updates user's display name
  /// Called from AccountScreen when user edits name
  Future<void> setDisplayName(String v) async =>
      _persist(() => displayName = v);

  /// Updates user's email address
  /// Called from AccountScreen when user edits email
  Future<void> setEmail(String v) async => _persist(() => email = v);

  /// Updates app language preference
  Future<void> setLanguage(String code) async =>
      _persist(() => languageCode = code);

  /// Updates location sharing preference
  Future<void> setShareLocation(bool v) async =>
      _persist(() => shareLocation = v);

  /// Updates analytics preference
  Future<void> setAnalyticsEnabled(bool v) async =>
      _persist(() => analyticsEnabled = v);
}
