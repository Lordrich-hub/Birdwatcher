import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/sighting.dart';

class FirestoreRestSightingsService {
  final String projectId;
  FirestoreRestSightingsService({required this.projectId});

  String get _base =>
      'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents';

  Future<List<String>> fetchTripIds() async {
    final url = Uri.parse('$_base/trips');
    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw Exception('Failed to load trips: ${res.statusCode} ${res.body}');
    }
    final body = json.decode(res.body) as Map<String, dynamic>;
    final docs = (body['documents'] as List?) ?? const [];
    return docs.map((d) => _extractIdFromName(d['name'] as String)).toList();
  }

  Future<List<Sighting>> fetchSightingsForTrip(String tripId) async {
    final url = Uri.parse('$_base/trips/$tripId/sightings');
    final res = await http.get(url);
    if (res.statusCode != 200) {
      // If the subcollection is empty, Firestore REST returns 200 with no documents; otherwise throw.
      throw Exception(
          'Failed to load sightings for trip $tripId: ${res.statusCode} ${res.body}');
    }
    final body = json.decode(res.body) as Map<String, dynamic>;
    final docs = (body['documents'] as List?) ?? const [];
    return docs
        .map((d) => _sightingFromRestDoc(d as Map<String, dynamic>, tripId))
        .toList();
  }

  Future<List<Sighting>> fetchAllSightingsAcrossTrips() async {
    final tripIds = await fetchTripIds();
    final List<Sighting> all = [];
    for (final t in tripIds) {
      final items = await fetchSightingsForTrip(t);
      all.addAll(items);
    }
    all.sort((a, b) =>
        (b.timestamp ?? DateTime(0)).compareTo(a.timestamp ?? DateTime(0)));
    return all;
  }

  // Helpers
  String _extractIdFromName(String name) {
    // name: projects/{pid}/databases/(default)/documents/trips/{tripId}
    final parts = name.split('/');
    return parts.isNotEmpty ? parts.last : name;
  }

  Sighting _sightingFromRestDoc(Map<String, dynamic> doc, String tripId) {
    final namePath = doc['name'] as String? ?? '';
    final id = _extractIdFromName(namePath);
    final fields = (doc['fields'] as Map<String, dynamic>?) ?? const {};
    final species = _readString(fields, 'species') ??
        _readString(fields, 'name') ??
        'Unknown';
    final imageUrl = _readString(fields, 'imageUrl');
    final location = _readString(fields, 'location');
    final ts = _readTimestamp(fields, 'updatedAt');
    return Sighting(
      id: id,
      tripId: tripId,
      species: species,
      imageUrl: (imageUrl != null && imageUrl.isNotEmpty) ? imageUrl : null,
      location: location,
      timestamp: ts,
    );
  }

  String? _readString(Map<String, dynamic> fields, String key) {
    final v = fields[key];
    if (v is Map<String, dynamic>) {
      if (v.containsKey('stringValue')) return v['stringValue'] as String?;
      if (v.containsKey('nullValue')) return null;
    }
    return null;
  }

  DateTime? _readTimestamp(Map<String, dynamic> fields, String key) {
    final v = fields[key];
    if (v is Map<String, dynamic>) {
      final s = v['timestampValue'] as String?;
      if (s != null) {
        return DateTime.tryParse(s)?.toUtc();
      }
    }
    return null;
  }
}
