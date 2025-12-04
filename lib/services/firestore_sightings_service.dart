import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sighting.dart';

class FirestoreSightingsService {
  final FirebaseFirestore _db;

  FirestoreSightingsService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  /// Streams all sightings across all trips using a collectionGroup query.
  /// Each sighting includes the derived tripId from its parent path.
  Stream<List<Sighting>> streamAllSightings() {
    return _db.collectionGroup('sightings').snapshots().map((query) {
      final items = query.docs.map((doc) => Sighting.fromDoc(doc)).toList();
      items.sort((a, b) =>
          (b.timestamp ?? DateTime(0)).compareTo(a.timestamp ?? DateTime(0)));
      return items;
    });
  }

  /// Fetches all sightings once by looping trips -> sightings subcollections.
  /// Use this if you need a single aggregated fetch without live updates.
  Future<List<Sighting>> fetchAllSightingsOnce() async {
    final trips = await _db.collection('trips').get();
    final List<Sighting> all = [];
    for (final trip in trips.docs) {
      final sightingsSnap = await trip.reference.collection('sightings').get();
      for (final s in sightingsSnap.docs) {
        all.add(Sighting.fromDoc(s));
      }
    }
    all.sort((a, b) =>
        (b.timestamp ?? DateTime(0)).compareTo(a.timestamp ?? DateTime(0)));
    return all;
  }
}
