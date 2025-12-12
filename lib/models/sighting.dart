/// Import Cloud Firestore package for DocumentSnapshot type
/// (Note: We use REST API in practice, but this model supports both approaches)
import 'package:cloud_firestore/cloud_firestore.dart';

/// Sighting represents a lightweight bird observation record from Firebase
/// 
/// This is a simpler model compared to Bird - it only contains essential data
/// from the Firebase database. The full Bird model is created by enriching
/// a Sighting with BirdInfoService data.
/// 
/// Data flow:
/// Firebase → Sighting (this model) → enriched with BirdInfoService → Bird model
class Sighting {
  /// Unique identifier for this sighting document
  final String id;

  /// ID of the trip this sighting belongs to
  /// Firebase structure: /trips/{tripId}/sightings/{id}
  final String tripId;

  /// Bird species name (e.g., "Flamingo", "Blue Jay")
  final String species;

  /// Optional URL to bird photo stored in Firebase Storage or external source
  /// Nullable - some sightings may not have photos
  final String? imageUrl;

  /// Optional location where bird was spotted (e.g., "Central Park, NY")
  final String? location;

  /// Optional timestamp when bird was observed
  /// Used for sorting sightings by most recent
  final DateTime? timestamp;

  /// Constructor requiring essential fields
  /// 
  /// Why required vs optional?
  /// - id, tripId, species: Always needed to identify the sighting
  /// - imageUrl, location, timestamp: May be missing in Firebase data
  Sighting({
    required this.id,
    required this.tripId,
    required this.species,
    this.imageUrl,
    this.location,
    this.timestamp,
  });

  /// Factory constructor to create Sighting from Firestore DocumentSnapshot
  /// 
  /// This method handles Firebase SDK approach (alternative to our REST API)
  /// Supports multiple data formats and provides fallbacks for missing fields
  /// 
  /// Parameters:
  /// - doc: Firestore document snapshot containing sighting data
  /// 
  /// Returns: Sighting object with data extracted from document
  factory Sighting.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    // Extract data map from document (or empty map if null)
    final data = doc.data() ?? <String, dynamic>{};

    // Derive tripId from document path structure
    // Path format: projects/.../databases/.../documents/trips/{tripId}/sightings/{id}
    // doc.reference.parent = sightings collection
    // doc.reference.parent.parent = trip document
    final parentTripId = doc.reference.parent.parent?.id;

    // Try to get tripId from data field first, fallback to path-derived ID
    final tripId = (data['tripId'] as String?) ?? parentTripId ?? '';

    // Parse timestamp with multiple format support
    final ts = data['timestamp'];
    DateTime? when;
    if (ts is Timestamp) {
      // Case 1: Firestore Timestamp object (most common)
      when = ts.toDate();
    } else if (ts is int) {
      // Case 2: Epoch milliseconds (alternative format)
      when = DateTime.fromMillisecondsSinceEpoch(ts);
    }
    // Case 3: null or unrecognized format → when remains null

    // Create and return Sighting object
    return Sighting(
      id: doc.id, // Document ID from Firestore

      tripId: tripId, // Derived or extracted trip ID

      // Try 'species' field first, fallback to 'name', then 'Unknown'
      // This handles different naming conventions in the database
      species: (data['species'] as String?) ??
          (data['name'] as String?) ??
          'Unknown',

      // Optional fields - cast to String or null if missing
      imageUrl: data['imageUrl'] as String?,
      location: data['location'] as String?,

      // Parsed timestamp (or null)
      timestamp: when,
    );
  }
}
