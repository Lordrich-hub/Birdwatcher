import 'package:cloud_firestore/cloud_firestore.dart';

class Sighting {
  final String id;
  final String tripId;
  final String species;
  final String? imageUrl;
  final String? location;
  final DateTime? timestamp;

  Sighting({
    required this.id,
    required this.tripId,
    required this.species,
    this.imageUrl,
    this.location,
    this.timestamp,
  });

  factory Sighting.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    // Derive the tripId from the parent document (trips/{tripId}/sightings/{id})
    final parentTripId = doc.reference.parent.parent?.id;
    final tripId = (data['tripId'] as String?) ?? parentTripId ?? '';

    final ts = data['timestamp'];
    DateTime? when;
    if (ts is Timestamp) {
      when = ts.toDate();
    } else if (ts is int) {
      // Support epoch millis if used
      when = DateTime.fromMillisecondsSinceEpoch(ts);
    }

    return Sighting(
      id: doc.id,
      tripId: tripId,
      species: (data['species'] as String?) ??
          (data['name'] as String?) ??
          'Unknown',
      imageUrl: data['imageUrl'] as String?,
      location: data['location'] as String?,
      timestamp: when,
    );
  }
}
