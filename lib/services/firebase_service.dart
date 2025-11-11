import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/bird.dart';

class FirebaseService {
  static const String baseUrl = 'https://firestore.googleapis.com/v1';
  static const String projectId = 'bird-watcher-5477f';

  // Fetch all trips
  static Future<List<String>> fetchTripIds() async {
    try {
      const url =
          '$baseUrl/projects/$projectId/databases/(default)/documents/trips';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<String> tripIds = [];

        if (data['documents'] != null) {
          for (var doc in data['documents']) {
            // Extract trip ID from document name
            String docName = doc['name'];
            String tripId = docName.split('/').last;
            tripIds.add(tripId);
          }
        }

        return tripIds;
      } else {
        print('Failed to fetch trips: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching trips: $e');
      return [];
    }
  }

  // Fetch sightings for a specific trip
  static Future<List<Bird>> fetchSightings(String tripId) async {
    try {
      final url =
          '$baseUrl/projects/$projectId/databases/(default)/documents/trips/$tripId/sightings';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<Bird> birds = [];

        if (data['documents'] != null) {
          for (var doc in data['documents']) {
            try {
              birds.add(Bird.fromFirestore(doc));
            } catch (e) {
              print('Error parsing bird document: $e');
            }
          }
        }

        return birds;
      } else {
        print('Failed to fetch sightings: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching sightings: $e');
      return [];
    }
  }

  // Fetch all sightings from all trips
  static Future<List<Bird>> fetchAllSightings() async {
    try {
      final tripIds = await fetchTripIds();
      final List<Bird> allBirds = [];

      for (String tripId in tripIds) {
        final sightings = await fetchSightings(tripId);
        allBirds.addAll(sightings);
      }

      return allBirds;
    } catch (e) {
      print('Error fetching all sightings: $e');
      return [];
    }
  }

  // Fetch sightings from specific trip (using the URL you provided)
  static Future<List<Bird>> fetchSightingsFromTrip(String tripId) async {
    return await fetchSightings(tripId);
  }
}
