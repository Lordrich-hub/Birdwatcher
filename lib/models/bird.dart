import 'package:intl/intl.dart';

class Bird {
  final String name;
  final String scientificName;
  final String description;
  final String mainImage;
  final List<String> galleryImages;
  final String date;
  final String time;
  final String location;
  final List<String> species;
  final int quantity;
  final String weather;

  Bird({
    required this.name,
    required this.scientificName,
    required this.description,
    required this.mainImage,
    required this.galleryImages,
    required this.date,
    required this.time,
    required this.location,
    required this.species,
    required this.quantity,
    required this.weather,
  });

  // Factory constructor to create a Bird from Firestore document
  factory Bird.fromFirestore(Map<String, dynamic> doc) {
    final fields = doc['fields'] ?? {};

    // Helper function to extract string value from Firestore format
    String getStringValue(Map<String, dynamic>? field,
        [String defaultValue = '']) {
      if (field == null) return defaultValue;
      return field['stringValue'] ?? defaultValue;
    }

    // Helper function to extract integer value
    int getIntValue(Map<String, dynamic>? field, [int defaultValue = 0]) {
      if (field == null) return defaultValue;
      if (field['integerValue'] != null) {
        return int.tryParse(field['integerValue'].toString()) ?? defaultValue;
      }
      return defaultValue;
    }

    // Helper function to extract array of strings
    List<String> getArrayValue(Map<String, dynamic>? field) {
      if (field == null || field['arrayValue'] == null) return [];
      final values = field['arrayValue']['values'] as List<dynamic>? ?? [];
      return values
          .map((v) => (v['stringValue'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    // Helper function to format timestamp
    String formatTimestamp(Map<String, dynamic>? field, String format) {
      if (field == null || field['timestampValue'] == null) {
        return DateFormat(format).format(DateTime.now());
      }
      try {
        final timestamp = DateTime.parse(field['timestampValue']);
        return DateFormat(format).format(timestamp);
      } catch (e) {
        return DateFormat(format).format(DateTime.now());
      }
    }

    // Extract bird name - try commonName first, then species
    String birdName = getStringValue(fields['commonName']);
    if (birdName.isEmpty) {
      birdName = getStringValue(fields['species'], 'Unknown Bird');
    }

    // Extract scientific name
    String scientificName = getStringValue(fields['scientificName'], birdName);

    // Extract description or notes
    String description = getStringValue(fields['notes']);
    if (description.isEmpty) {
      description =
          getStringValue(fields['description'], 'No description available.');
    }

    // Extract location
    String location = getStringValue(fields['location'], 'Unknown Location');

    // Extract quantity/count
    int quantity = getIntValue(fields['count'], 1);
    if (quantity == 0) {
      quantity = getIntValue(fields['quantity'], 1);
    }

    // Extract weather
    String weather = getStringValue(fields['weather'], 'Unknown');

    // Format date and time
    String date = formatTimestamp(fields['date'], 'EEE dd MMM yyyy');
    String time = formatTimestamp(fields['time'], 'HH:mm');

    // Try to get end time if available
    if (fields['endTime'] != null) {
      String endTime = formatTimestamp(fields['endTime'], 'HH:mm');
      time = '$time - $endTime';
    }

    // Extract species list
    List<String> speciesList = getArrayValue(fields['species']);
    if (speciesList.isEmpty && scientificName.isNotEmpty) {
      speciesList = [scientificName];
    }

    // Extract images - support both 'images' array and 'imageUrl' single field
    List<String> images = getArrayValue(fields['images']);

    // If no images array, try imageUrl field
    if (images.isEmpty) {
      String imageUrl = getStringValue(fields['imageUrl']);
      if (imageUrl.isNotEmpty) {
        images = [imageUrl];
      }
    }

    String mainImage = images.isNotEmpty ? images[0] : birdName.toLowerCase();
    List<String> galleryImages = images.isNotEmpty
        ? images
        : [mainImage, mainImage, mainImage, mainImage];

    return Bird(
      name: birdName,
      scientificName: scientificName,
      description: description,
      mainImage: mainImage,
      galleryImages: galleryImages,
      date: date,
      time: time,
      location: location,
      species: speciesList,
      quantity: quantity,
      weather: weather,
    );
  }
}

// Sample bird data
final List<Bird> sampleBirds = [
  Bird(
    name: 'Flamingo',
    scientificName: 'Phoenicopterus',
    description:
        'Flamingos are a type of wading bird in the family Phoenicopteridae. They are known for their bright pink feathers, stilt-like legs and S-shaped neck. The pink color comes from the food they eat - algae and crustaceans.',
    mainImage: 'flamingo',
    galleryImages: ['flamingo', 'flamingo', 'flamingo', 'flamingo'],
    date: 'Wed 22 Oct 2025',
    time: '12:28 - 6:54',
    location: 'Madewa Garden',
    species: ['Migratorius', 'Ruber', 'Roseus'],
    quantity: 15,
    weather: 'Sunny',
  ),
  Bird(
    name: 'Blue Jay',
    scientificName: 'Cyanocitta cristata',
    description:
        'The Blue Jay is a passerine bird in the family Corvidae. It is resident in eastern North America and is notable for its intelligence, complex social systems, and bold, aggressive personality.',
    mainImage: 'blue_jay',
    galleryImages: ['blue_jay', 'blue_jay', 'blue_jay', 'blue_jay'],
    date: 'Thu 23 Oct 2025',
    time: '08:15 - 10:30',
    location: 'Central Park',
    species: ['Cristata', 'Stelgidopteryx'],
    quantity: 3,
    weather: 'Partly Cloudy',
  ),
  Bird(
    name: 'Eagle',
    scientificName: 'Aquila chrysaetos',
    description:
        'The Golden Eagle is one of the best-known birds of prey in the Northern Hemisphere. It is the most widely distributed species of eagle. These birds are dark brown with lighter golden-brown plumage on their heads and necks.',
    mainImage: 'eagle',
    galleryImages: ['eagle', 'eagle', 'eagle', 'eagle'],
    date: 'Fri 24 Oct 2025',
    time: '14:00 - 16:45',
    location: 'Mountain Ridge',
    species: ['Chrysaetos', 'Raptor'],
    quantity: 2,
    weather: 'Clear',
  ),
  Bird(
    name: 'Hummingbird',
    scientificName: 'Trochilidae',
    description:
        'Hummingbirds are the smallest birds, with most species measuring 7.5–13 cm. They are known for their ability to hover by rapidly flapping their wings 12–80 times per second. They can fly backwards and are the only birds able to do so.',
    mainImage: 'hummingbird',
    galleryImages: ['hummingbird', 'hummingbird', 'hummingbird', 'hummingbird'],
    date: 'Sat 25 Oct 2025',
    time: '09:00 - 11:20',
    location: 'Garden Sanctuary',
    species: ['Archilochus', 'Colubris'],
    quantity: 8,
    weather: 'Sunny',
  ),
  Bird(
    name: 'Peacock',
    scientificName: 'Pavo cristatus',
    description:
        'The Indian Peafowl, also known as the common peafowl, is a peafowl species native to the Indian subcontinent. The male, or peacock, is predominantly blue with a fan-like crest and long train that can be erected and expanded in display.',
    mainImage: 'peacock',
    galleryImages: ['peacock', 'peacock', 'peacock', 'peacock'],
    date: 'Sun 26 Oct 2025',
    time: '07:30 - 12:00',
    location: 'Royal Gardens',
    species: ['Cristatus', 'Muticus'],
    quantity: 5,
    weather: 'Warm',
  ),
  Bird(
    name: 'Robin',
    scientificName: 'Turdus migratorius',
    description:
        'The American Robin is a migratory songbird. It is named after the European robin because of its reddish-orange breast, though the two species are not closely related. The American Robin is active mostly during the day.',
    mainImage: 'robin',
    galleryImages: ['robin', 'robin', 'robin', 'robin'],
    date: 'Mon 27 Oct 2025',
    time: '06:00 - 08:30',
    location: 'Backyard',
    species: ['Migratorius', 'Confinis'],
    quantity: 12,
    weather: 'Cloudy',
  ),
];
