/// Import Dart's built-in JSON encoder/decoder for parsing API responses
import 'dart:convert';

/// Import HTTP package for making REST API calls to Firebase
import 'package:http/http.dart' as http;

/// Import the lightweight Sighting model that represents a bird sighting
import '../models/sighting.dart';

/// Service class that handles all communication with Firebase Firestore via REST API
///
/// Why use REST API instead of Firebase SDK?
/// 1. Lighter weight - doesn't require full Firebase SDK dependencies
/// 2. More control over HTTP requests and error handling
/// 3. Works across platforms without platform-specific setup
/// 4. Educational value - demonstrates direct API interaction
class FirestoreRestSightingsService {
  /// Firebase project ID used to construct API endpoints
  /// This is the unique identifier for our Firebase project (bird-watcher-5477f)
  final String projectId;

  /// Constructor requires project ID to function
  /// Using 'required' ensures we can't create service without valid project ID
  FirestoreRestSightingsService({required this.projectId});

  /// Private getter that constructs the base URL for all Firestore REST API calls
  /// Format: https://firestore.googleapis.com/v1/projects/{projectId}/databases/(default)/documents
  /// This is the standard Firestore REST API endpoint structure
  String get _base =>
      'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents';

  /// Fetches all trip IDs from the 'trips' collection in Firestore
  ///
  /// Returns: List of trip ID strings (e.g., ["trip1", "trip2", ...])
  /// Throws: Exception if HTTP request fails (non-200 status code)
  ///
  /// This is step 1 in our data retrieval process:
  /// 1. Get all trip IDs from /trips collection
  /// 2. For each trip, fetch its sightings subcollection
  Future<List<String>> fetchTripIds() async {
    // Construct URL to fetch all documents in the 'trips' collection
    final url = Uri.parse('$_base/trips');

    // Make HTTP GET request to Firestore REST API
    final res = await http.get(url);

    // Check if request was successful (200 OK)
    // If not, throw exception with status code and error body for debugging
    if (res.statusCode != 200) {
      throw Exception('Failed to load trips: ${res.statusCode} ${res.body}');
    }

    // Parse JSON response body into a Dart Map
    final body = json.decode(res.body) as Map<String, dynamic>;

    // Extract 'documents' array from response
    // If it doesn't exist, use empty list (no trips found)
    final docs = (body['documents'] as List?) ?? const [];

    // Extract trip ID from each document's 'name' field and return as list
    // The 'name' field contains full path, so we extract just the ID
    return docs.map((d) => _extractIdFromName(d['name'] as String)).toList();
  }

  /// Fetches all sightings for a specific trip from the sightings subcollection
  ///
  /// Parameters:
  /// - tripId: The ID of the trip whose sightings we want to fetch
  ///
  /// Returns: List of Sighting objects for this trip
  /// Throws: Exception if HTTP request fails
  ///
  /// This accesses the subcollection structure: /trips/{tripId}/sightings
  Future<List<Sighting>> fetchSightingsForTrip(String tripId) async {
    // Construct URL to fetch all documents in this trip's sightings subcollection
    final url = Uri.parse('$_base/trips/$tripId/sightings');

    // Make HTTP GET request to fetch sightings
    final res = await http.get(url);

    // Check for successful response
    // Note: Firestore returns 200 with no documents for empty subcollections
    if (res.statusCode != 200) {
      throw Exception(
          'Failed to load sightings for trip $tripId: ${res.statusCode} ${res.body}');
    }

    // Parse JSON response
    final body = json.decode(res.body) as Map<String, dynamic>;

    // Extract documents array (or empty list if no sightings)
    final docs = (body['documents'] as List?) ?? const [];

    // Convert each Firestore document to a Sighting object
    // Pass tripId so each sighting knows which trip it belongs to
    return docs
        .map((d) => _sightingFromRestDoc(d as Map<String, dynamic>, tripId))
        .toList();
  }

  /// Fetches ALL sightings across ALL trips, sorted by most recent first
  ///
  /// Returns: List of all Sighting objects from all trips, newest first
  ///
  /// This is the main method used by BirdListScreen to populate the UI
  /// Process:
  /// 1. Fetch all trip IDs
  /// 2. For each trip, fetch its sightings
  /// 3. Combine all sightings into one list
  /// 4. Sort by timestamp (newest first)
  Future<List<Sighting>> fetchAllSightingsAcrossTrips() async {
    // Step 1: Get all trip IDs
    final tripIds = await fetchTripIds();

    // Create empty list to accumulate all sightings
    final List<Sighting> all = [];

    // Step 2: For each trip, fetch its sightings and add to list
    for (final t in tripIds) {
      final items = await fetchSightingsForTrip(t);
      all.addAll(items);
    }

    // Step 3: Sort all sightings by timestamp, newest first
    // Use DateTime(0) as fallback for null timestamps (very old date)
    // Reverse comparison (b.compareTo(a)) gives descending order
    all.sort((a, b) =>
        (b.timestamp ?? DateTime(0)).compareTo(a.timestamp ?? DateTime(0)));

    return all;
  }

  // ============ HELPER METHODS ============
  // These private methods assist with data extraction and type safety

  /// Extracts the document ID from a Firestore document name path
  ///
  /// Firestore REST API returns document names as full paths like:
  /// "projects/{pid}/databases/(default)/documents/trips/{tripId}"
  ///
  /// We only need the last segment (tripId), so we split by '/' and take the last part
  String _extractIdFromName(String name) {
    // Split path by '/' separator
    final parts = name.split('/');
    // Return last segment if exists, otherwise return full name as fallback
    return parts.isNotEmpty ? parts.last : name;
  }

  /// Converts a Firestore REST API document into a Sighting object
  ///
  /// Parameters:
  /// - doc: The raw JSON document from Firestore REST API
  /// - tripId: The trip this sighting belongs to
  ///
  /// Returns: A properly structured Sighting object
  ///
  /// Firestore REST API uses special value types:
  /// - stringValue for strings
  /// - timestampValue for dates
  /// - nullValue for null fields
  Sighting _sightingFromRestDoc(Map<String, dynamic> doc, String tripId) {
    // Extract document ID from full path name
    final namePath = doc['name'] as String? ?? '';
    final id = _extractIdFromName(namePath);

    // Extract 'fields' object which contains all document data
    final fields = (doc['fields'] as Map<String, dynamic>?) ?? const {};

    // Extract species name (try 'species' field, fallback to 'name', then 'Unknown')
    // This handles different field naming conventions in the database
    final species = _readString(fields, 'species') ??
        _readString(fields, 'name') ??
        'Unknown';

    // Extract other fields using helper methods for type safety
    final imageUrl = _readString(fields, 'imageUrl');
    final location = _readString(fields, 'location');
    final ts = _readTimestamp(fields, 'updatedAt');

    // Create and return Sighting object
    // Only include imageUrl if it exists and is not empty
    return Sighting(
      id: id,
      tripId: tripId,
      species: species,
      imageUrl: (imageUrl != null && imageUrl.isNotEmpty) ? imageUrl : null,
      location: location,
      timestamp: ts,
    );
  }

  /// Safely reads a string value from Firestore REST API fields
  ///
  /// Parameters:
  /// - fields: The 'fields' object from a Firestore document
  /// - key: The field name to read
  ///
  /// Returns: The string value, or null if field doesn't exist or is null
  ///
  /// Firestore REST API wraps values in type objects:
  /// {"stringValue": "actual text"} or {"nullValue": null}
  String? _readString(Map<String, dynamic> fields, String key) {
    final v = fields[key];
    // Check if value exists and is a map (Firestore value wrapper)
    if (v is Map<String, dynamic>) {
      // Extract string value if it exists
      if (v.containsKey('stringValue')) return v['stringValue'] as String?;
      // Return null if explicitly marked as null
      if (v.containsKey('nullValue')) return null;
    }
    // Field doesn't exist or is wrong type
    return null;
  }

  /// Safely reads a timestamp value from Firestore REST API fields
  ///
  /// Parameters:
  /// - fields: The 'fields' object from a Firestore document
  /// - key: The field name to read
  ///
  /// Returns: DateTime object in UTC, or null if field doesn't exist or parse fails
  ///
  /// Firestore timestamps are ISO 8601 strings: "2025-12-03T14:30:00Z"
  DateTime? _readTimestamp(Map<String, dynamic> fields, String key) {
    final v = fields[key];
    // Check if value is a Firestore timestamp wrapper
    if (v is Map<String, dynamic>) {
      // Extract timestamp string
      final s = v['timestampValue'] as String?;
      if (s != null) {
        // Parse ISO 8601 string to DateTime and convert to UTC
        return DateTime.tryParse(s)?.toUtc();
      }
    }
    // Field doesn't exist or failed to parse
    return null;
  }
}
