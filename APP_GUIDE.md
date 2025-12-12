# Bird Watcher App - Complete Developer Guide

## Table of Contents
1. [App Overview](#app-overview)
2. [Project Structure](#project-structure)
3. [How the App Flows](#how-the-app-flows)
4. [Key Files & What They Do](#key-files--what-they-do)
5. [Data Flow Explanation](#data-flow-explanation)
6. [Firebase Integration](#firebase-integration)
7. [User Interface Structure](#user-interface-structure)

---

## App Overview

**Bird Watcher** is a Flutter application that helps users track and document bird sightings. The app:
- Fetches bird sighting data from Firebase Firestore
- Displays sightings in a list view
- Shows detailed information when a user taps on a bird
- Allows users to manage their profile and settings
- Uses Firebase REST API to retrieve data without needing Firebase SDK bindings

---

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/                            # Data structures
│   ├── bird.dart                      # Bird data model
│   ├── sighting.dart                  # Sighting data model
│   └── user.dart                      # User profile model
├── providers/                         # State management
│   └── user_profile_provider.dart     # User profile state (Provider)
├── services/                          # Business logic & API calls
│   ├── firebase_service.dart          # Firebase config
│   ├── firestore_rest_sightings_service.dart  # REST API for sightings
│   ├── firestore_sightings_service.dart       # SDK-based sightings
│   └── bird_info_service.dart         # Bird enrichment data
├── screens/                           # UI Screens
│   ├── bird_list_screen.dart          # Home screen - list of sightings
│   ├── bird_detail_screen.dart        # Detail screen for single bird
│   ├── bird_description_screen.dart   # Full description page
│   ├── account_screen.dart            # User account settings
│   ├── settings_screen.dart           # App settings
│   └── [other screens...]
└── assets/                            # Images, fonts, etc
    └── images/
        └── birds/
            └── flamingo1.jpg          # Fallback image
```

---

## How the App Flows

### 1. **App Startup** (`main.dart`)

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();  // Initialize Firebase
  } catch (_) {
    // Continue if Firebase config missing
  }
  final profile = UserProfileProvider();
  profile.load();  // Load saved user profile
  runApp(ChangeNotifierProvider(
    create: (_) => profile,
    child: const BirdWatcherApp(),  // Start the app
  ));
}
```

**What happens:**
- App initializes Flutter bindings
- Firebase is initialized (if config available)
- User profile is loaded from local storage
- Provider is set up for state management
- App widget is created

---

### 2. **Main App Widget** (Still in `main.dart`)

The app creates a **Material Design** interface with:
- **Color scheme** based on teal (primary color)
- **Theme** with rounded corners (Material 3)
- **Routes** for different screens

**Default Route:** Opens `BirdListScreen` (home page)

---

### 3. **Bird List Screen** (`lib/screens/bird_list_screen.dart`)

**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\screens\bird_list_screen.dart`

**What it does:**
1. When screen loads (`initState`), it calls the Firebase service to fetch all sightings
2. Shows a loading spinner while data is being fetched
3. Displays each sighting as a card in a scrollable list
4. Each card shows:
   - Bird image (from Firebase URL, falls back to flamingo asset)
   - Bird name
   - Date and time of sighting
   - Location
5. User can tap a card to view details

**Key code:**
```dart
void initState() {
  super.initState();
  _loadSightings();  // Fetch data from Firebase
}

void _loadSightings() {
  setState(() {
    _sightingsFuture = _rest.fetchAllSightingsAcrossTrips();
  });
}
```

**State variables:**
- `_sightingsFuture`: Holds the async task of fetching sightings
- `_rest`: Instance of FirestoreRestSightingsService (API client)

---

### 4. **Tap a Bird Card → Bird Detail Screen**

**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\screens\bird_detail_screen.dart`

When user taps a bird sighting, they navigate to the detail screen which shows:

1. **Main Image** (top)
   - Large bird photo (280px height)
   - Date & time overlay at bottom
   - Image source: Firebase URL or fallback to flamingo.jpg

2. **Bird Info Card**
   - Bird name (e.g., "Peacock")
   - Scientific name (e.g., "Pavo cristatus")
   - Gallery images scroll (horizontal)

3. **Description Button**
   - Tapping it opens `BirdDescriptionScreen`
   - Shows full description text

4. **Details Card** (at bottom)
   - Location of sighting
   - Species information
   - Quantity observed
   - Weather conditions

---

### 5. **Settings Navigation**

**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\screens\settings_screen.dart`

User taps the gear ⚙️ icon in top-right corner:
- Account settings
- Privacy & Security
- Language
- Help
- About

---

## Key Files & What They Do

### **models/bird.dart**
**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\models\bird.dart`

Defines the `Bird` class - the data structure representing a bird sighting.

**Properties:**
```dart
class Bird {
  final String name;              // e.g., "Peacock"
  final String scientificName;    // e.g., "Pavo cristatus"
  final String description;       // Full description text
  final String mainImage;         // URL or asset path to main photo
  final List<String> galleryImages;  // URLs to other photos
  final String date;              // Sighting date (e.g., "2025-12-06")
  final String time;              // Sighting time (e.g., "14:30")
  final String location;          // Where bird was seen
  final List<String> species;     // Related species
  final int quantity;             // How many seen
  final String weather;           // Weather conditions
}
```

**Factory Constructor** (How data is created from Firebase):
```dart
factory Bird.fromFirestore(Map<String, dynamic> doc) {
  // Parses Firebase REST response and creates Bird object
  // Handles missing fields gracefully with defaults
}
```

---

### **services/firestore_rest_sightings_service.dart**
**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\services\firestore_rest_sightings_service.dart`

**Purpose:** Fetches bird sighting data from Firebase using REST API (not SDK)

**Key Methods:**

#### 1. `fetchTripIds()` 
Fetches all trip IDs from Firestore:
```dart
Future<List<String>> fetchTripIds() async {
  final url = Uri.parse('$_base/trips');
  final res = await http.get(url);
  // Returns list of trip IDs
}
```

#### 2. `fetchSightingsForTrip(tripId)`
Gets all bird sightings for a specific trip:
```dart
Future<List<Sighting>> fetchSightingsForTrip(String tripId) async {
  final url = Uri.parse('$_base/trips/$tripId/sightings');
  final res = await http.get(url);
  // Returns list of sightings from that trip
}
```

#### 3. `fetchAllSightingsAcrossTrips()`
Gets ALL sightings from ALL trips and sorts by date:
```dart
Future<List<Sighting>> fetchAllSightingsAcrossTrips() async {
  final tripIds = await fetchTripIds();  // Get all trips
  for (final t in tripIds) {
    final items = await fetchSightingsForTrip(t);  // Get sightings per trip
    all.addAll(items);  // Combine all
  }
  all.sort(...);  // Sort by newest first
  return all;
}
```

**Important Details:**
- Uses REST API URLs: `https://firestore.googleapis.com/v1/projects/{projectId}/databases/(default)/documents`
- Project ID: `bird-watcher-5477f` (set in `bird_list_screen.dart`)
- Converts Firestore REST format to `Sighting` objects

---

### **services/bird_info_service.dart**
**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\services\bird_info_service.dart`

**Purpose:** Enriches sighting data with detailed bird information

**What it does:**
1. Takes a sighting's bird name
2. Looks up additional details (scientific name, description, images)
3. Creates a `Bird` object with full information

**Key Method:**
```dart
Future<Bird> getBirdDetails(String birdName) {
  // Searches for bird name in local database
  // Returns Bird with complete details
}
```

---

### **models/sighting.dart**
**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\models\sighting.dart`

Represents a single bird sighting event.

**Key properties:**
```dart
class Sighting {
  final String id;              // Unique ID
  final String tripId;          // Which trip it belongs to
  final String birdName;        // Name of bird (e.g., "Peacock")
  final String? description;    // Optional description
  final String date;            // When seen
  final String time;            // What time
  final String location;        // Where seen
  final DateTime? timestamp;    // For sorting
  final String? imageUrl;       // Photo from Firebase
}
```

---

### **providers/user_profile_provider.dart**
**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\providers\user_profile_provider.dart`

**Purpose:** Manages user profile state (name, email, preferences)

**What it provides:**
```dart
class UserProfileProvider extends ChangeNotifier {
  String displayName;      // User's display name
  String email;            // User's email
  String language;         // App language preference
  bool darkMode;           // Dark mode toggle
  
  // Methods to update data
  void setDisplayName(String name) { ... }
  void setEmail(String email) { ... }
  void load() { ... }      // Load from device storage
  void save() { ... }      // Save to device storage
}
```

**Used by:**
- Account screen to display/edit user info
- Settings screen for preferences

---

### **screens/account_screen.dart**
**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\screens\account_screen.dart`

**What it does:**
1. Shows user profile information (Name, Email, Phone)
2. Allows editing name and email via dialog
3. Shows security options (Change Password, 2FA)
4. Deletes account button

**Key methods:**

#### `_editField()` - Dialog for editing user info
```dart
Future<void> _editField(BuildContext context, UserProfileProvider profile,
    String label, String initial, Future<void> Function(String) saver) async {
  // Shows AlertDialog with text field
  // User types new value
  // Calls saver function to update profile
}
```

---

### **screens/bird_detail_screen.dart**
**Location:** `c:\Users\Lenovo\Bird_watcher_App\lib\screens\bird_detail_screen.dart`

**What it displays:**

1. **Main Image** (`_buildMainImage()`)
   - 280px tall image container
   - Date/time info overlay
   - Image source: Firebase URL → falls back to flamingo asset

2. **Bird Info Card** (`_buildBirdInfoCard()`)
   - Bird name (large bold text)
   - Scientific name (smaller gray text)
   - Gallery images (horizontal scroll)
   - Description button
   - Weather/location badges

3. **Bird Details Card** (`_buildBirdDetailCard()`)
   - Location
   - Species info
   - Quantity
   - Weather conditions

**Important Code:**
```dart
// Image loading with fallback:
bird.mainImage.startsWith('http')
    ? Image.network(bird.mainImage, errorBuilder: ...)  // Try Firebase URL
    : Image.asset(_flamingoPath)  // Fall back to flamingo.jpg
```

---

## Data Flow Explanation

### **Complete Data Flow Journey:**

```
1. USER LAUNCHES APP
   ↓
2. main.dart → Firebase initialized, Provider created
   ↓
3. BirdListScreen loads → Calls FirestoreRestSightingsService
   ↓
4. Service makes REST API call:
   GET https://firestore.googleapis.com/v1/projects/bird-watcher-5477f/databases/(default)/documents/trips
   ↓
5. Gets list of trip IDs (e.g., ["trip1", "trip2"])
   ↓
6. For each trip, calls:
   GET https://firestore.googleapis.com/v1/projects/bird-watcher-5477f/databases/(default)/documents/trips/{tripId}/sightings
   ↓
7. Parses REST JSON responses → Creates Sighting objects
   ↓
8. Combines all sightings, sorts by date (newest first)
   ↓
9. FutureBuilder in BirdListScreen displays each as a card
   ↓
10. USER TAPS A CARD
    ↓
11. Navigation to BirdDetailScreen passes the Bird object
    ↓
12. BirdDetailScreen calls BirdInfoService to enrich data
    ↓
13. Service looks up bird details (scientific name, full description, images)
    ↓
14. Detail screen displays complete bird information
    ↓
15. USER CAN:
    - Scroll through gallery images
    - Tap "Description" button for full text
    - Go back to list
```

---

## Firebase Integration

### **Firebase Project ID**
`bird-watcher-5477f`

### **Firestore Structure**
```
Firestore Database:
└── trips (collection)
    ├── trip1 (document)
    │   └── sightings (subcollection)
    │       ├── sighting1 (document with bird name, date, location, etc)
    │       └── sighting2
    └── trip2
        └── sightings
            └── sighting...
```

### **How Data is Fetched (REST API)**

Instead of using Firebase SDK, the app uses HTTP REST calls:

**URL Format:**
```
https://firestore.googleapis.com/v1/projects/{projectId}/databases/(default)/documents/{collection}/{docId}/{subcollection}
```

**Example:**
```
https://firestore.googleapis.com/v1/projects/bird-watcher-5477f/databases/(default)/documents/trips/trip1/sightings
```

**Response Format (JSON):**
```json
{
  "documents": [
    {
      "name": "projects/.../trips/trip1/sightings/sighting1",
      "fields": {
        "birdName": { "stringValue": "Peacock" },
        "date": { "stringValue": "2025-12-06" },
        "time": { "stringValue": "14:30" },
        "location": { "stringValue": "Park" }
      }
    }
  ]
}
```

The app parses this JSON and creates Bird/Sighting objects.

---

## User Interface Structure

### **App Navigation Routes**

Defined in `main.dart`:

```dart
routes: {
  '/': (context) => const BirdListScreen(),           // Home
  '/settings': (context) => const SettingsScreen(),   // Settings
  '/account': (context) => const AccountScreen(),     // Account
  '/privacy': (context) => const PrivacySecurityScreen(),
  '/language': (context) => const LanguageScreen(),
  '/help': (context) => const HelpScreen(),
  '/about': (context) => const AboutScreen(),
}
```

### **Color Scheme**

**Primary Color:** Teal (Material 3)

Set in `main.dart`:
```dart
final baseColorScheme = ColorScheme.fromSeed(
  seedColor: Colors.teal,  // ← Main app color
  brightness: Brightness.light,
);
```

### **Screen Breakdown**

| Screen | File | Purpose |
|--------|------|---------|
| **Bird List** | `bird_list_screen.dart` | Home - shows all sightings |
| **Bird Detail** | `bird_detail_screen.dart` | Shows detailed info for one bird |
| **Description** | `bird_description_screen.dart` | Full description text |
| **Account** | `account_screen.dart` | User profile settings |
| **Settings** | `settings_screen.dart` | App settings |
| **Privacy** | `privacy_security_screen.dart` | Privacy options |
| **Language** | `language_screen.dart` | Language selection |
| **Help** | `help_screen.dart` | FAQ/Help |
| **About** | `about_screen.dart` | App info |

---

## Common Questions Answered

### **Q: Where is bird image data coming from?**
**A:** 
- **Primary:** Firebase Firestore documents contain `imageUrl` fields
- **Fallback:** `assets/images/birds/flamingo1.jpg` (local asset)
- **Code location:** `bird_detail_screen.dart` lines ~55-75

### **Q: How does the app know which birds are which?**
**A:**
- Each sighting has a `birdName` field (e.g., "Peacock")
- `BirdInfoService` looks up this name in a database
- Returns full Bird object with scientific name, description, images
- **File:** `bird_info_service.dart`

### **Q: Where is user data stored?**
**A:**
- **Local Device:** Preferences are saved to device storage via `UserProfileProvider`
- **Firebase:** Sightings are stored in Firestore (read-only by the app)
- **Code location:** `providers/user_profile_provider.dart`

### **Q: How long does the app take to load?**
**A:**
- Depends on internet connection
- REST API calls to Firebase may take 1-5 seconds
- App shows loading spinner while fetching
- Uses `FutureBuilder` widget for async data

### **Q: What if Firebase is unavailable?**
**A:**
- App shows an error card with retry button
- See `bird_list_screen.dart` lines ~65-100
- User can tap "Retry" to reload data

### **Q: How do I add a new bird to the system?**
**A:**
- Add a new document to `trips/{tripId}/sightings/` in Firestore
- Include fields: `birdName`, `date`, `time`, `location`, `imageUrl`
- Next time user refreshes or reopens app, new bird appears

### **Q: Where is the duplicate bird image removed?**
**A:**
- Old code had two bird images in detail screen
- Removed the duplicate (lower image)
- Kept main image at top
- Kept gallery images
- **File:** `bird_detail_screen.dart` (~line 155)

---

## Quick Reference: Finding Things

| What | Where |
|------|-------|
| App startup code | `lib/main.dart` |
| Home screen | `lib/screens/bird_list_screen.dart` |
| Detail screen | `lib/screens/bird_detail_screen.dart` |
| Account/profile | `lib/screens/account_screen.dart` |
| Firebase data fetching | `lib/services/firestore_rest_sightings_service.dart` |
| Bird data structure | `lib/models/bird.dart` |
| Sighting data structure | `lib/models/sighting.dart` |
| User profile state | `lib/providers/user_profile_provider.dart` |
| Bird enrichment | `lib/services/bird_info_service.dart` |
| App theme colors | `lib/main.dart` lines 38-45 |
| Image assets | `assets/images/birds/` |

---

## Summary

The Bird Watcher app is a **data-driven Flutter application** that:
1. **Fetches** bird sighting data from Firebase Firestore via REST API
2. **Displays** sightings in a scrollable list
3. **Shows details** when user taps a sighting
4. **Manages** user profile via Provider state management
5. **Navigates** between multiple screens for different features

All communication with Firebase happens through REST HTTP calls, not the Firebase SDK, making the app lightweight and web-compatible.

---

**Last Updated:** December 6, 2025
**App Version:** 1.0
**Framework:** Flutter with Provider, Firebase REST API
