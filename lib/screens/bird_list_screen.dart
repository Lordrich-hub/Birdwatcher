import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sighting.dart';
import '../models/bird.dart';
import '../services/firestore_rest_sightings_service.dart';
import '../services/bird_info_service.dart';
import 'bird_detail_screen.dart';

class BirdListScreen extends StatefulWidget {
  const BirdListScreen({Key? key}) : super(key: key);

  @override
  State<BirdListScreen> createState() => _BirdListScreenState();
}

class _BirdListScreenState extends State<BirdListScreen> {
  Future<List<Sighting>>? _sightingsFuture;
  static const String _flamingoPath = 'assets/images/birds/flamingo1.jpg';
  final FirestoreRestSightingsService _rest =
      FirestoreRestSightingsService(projectId: 'bird-watcher-5477f');

  @override
  void initState() {
    super.initState();
    _loadSightings();
  }

  void _loadSightings() {
    setState(() {
      _sightingsFuture = _rest.fetchAllSightingsAcrossTrips();
    });
  }

  void _refresh() {
    _loadSightings();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'Bird Watcher',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: cs.onPrimaryContainer,
              ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: cs.onPrimaryContainer),
            onPressed: _refresh,
          ),
          IconButton(
            icon: Icon(Icons.settings_outlined, color: cs.onPrimaryContainer),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: _sightingsFuture == null
          ? Center(child: CircularProgressIndicator(color: cs.primary))
          : FutureBuilder<List<Sighting>>(
              future: _sightingsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator(color: cs.primary));
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.error_outline,
                                color: cs.error, size: 56),
                            const SizedBox(height: 12),
                            Text('Error loading sightings',
                                style: TextStyle(
                                    color: cs.onSurface,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: 260,
                              child: Text(
                                '${snapshot.error}',
                                style: TextStyle(
                                    color: cs.onSurfaceVariant, fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: _refresh,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final sightings = snapshot.data ?? const [];
                if (sightings.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, color: cs.primary, size: 60),
                        const SizedBox(height: 16),
                        Text('No sightings found',
                            style: TextStyle(
                                color: cs.onSurface,
                                fontSize: 18,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text('Pull down to refresh',
                            style:
                                TextStyle(color: cs.onSurface.withOpacity(.6))),
                      ],
                    ),
                  );
                }

                return _buildSightingsGrid(sightings);
              },
            ),
    );
  }

  Widget _buildSightingsGrid(List<Sighting> sightings) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Sightings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${sightings.length} sightings',
            style: TextStyle(color: Colors.grey[400], fontSize: 14),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              itemCount: sightings.length,
              itemBuilder: (context, index) {
                final s = sightings[index];
                return _buildSightingCard(context, s);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSightingCard(BuildContext context, Sighting s) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () {
        // Get comprehensive bird info automatically
        final birdInfo = BirdInfoService.instance.getBirdInfo(s.species);

        // Build rich description from bird database
        final description = '''${birdInfo.description}

📍 Habitat: ${birdInfo.habitat}

🍽️ Diet: ${birdInfo.diet}

📏 Size: ${birdInfo.size}

🦅 Wingspan: ${birdInfo.wingspan}

🌍 Conservation Status: ${birdInfo.conservationStatus}

🎭 Behavior: ${birdInfo.behavior}

🥚 Breeding: ${birdInfo.breeding}

🔊 Call/Sound: ${birdInfo.callSound}

✨ Interesting Facts:
${birdInfo.interestingFacts.map((f) => '• $f').join('\n')}

📌 Sighting Location: ${s.location ?? 'Unknown'}
🗓️ Sighting Date: ${s.timestamp?.toString().split(' ')[0] ?? 'Unknown'}''';

        // Convert Sighting to enriched Bird for detail screen
        final bird = Bird(
          name: s.species,
          scientificName: birdInfo.scientificName,
          location: s.location ?? 'Unknown',
          date: s.timestamp?.toString().split(' ')[0] ??
              DateFormat('yyyy-MM-dd').format(DateTime.now()),
          time: s.timestamp != null
              ? DateFormat('HH:mm').format(s.timestamp!)
              : '00:00',
          mainImage: s.imageUrl ?? '',
          galleryImages: [],
          description: description,
          species: [s.species],
          quantity: 1,
          weather: 'Unknown',
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BirdDetailScreen(bird: bird),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: (s.imageUrl != null && s.imageUrl!.startsWith('http'))
                    ? Image.network(
                        s.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Image.asset(_flamingoPath, fit: BoxFit.cover),
                      )
                    : Image.asset(
                        _flamingoPath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: _getBirdColors(s.species),
                            ),
                          ),
                          child: Center(
                            child: Icon(_getBirdIcon(s.species),
                                size: 60, color: Colors.white),
                          ),
                        ),
                      ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.species,
                          style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(Icons.location_on,
                            size: 14, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            s.location ?? 'Unknown location',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getBirdColors(String birdName) {
    switch (birdName.toLowerCase()) {
      case 'flamingo':
        return [const Color(0xFFFF6B9D), const Color(0xFFFF1744)];
      case 'blue jay':
        return [const Color(0xFF2196F3), const Color(0xFF1976D2)];
      case 'eagle':
        return [const Color(0xFF8D6E63), const Color(0xFF5D4037)];
      case 'hummingbird':
        return [const Color(0xFF4CAF50), const Color(0xFF2E7D32)];
      case 'peacock':
        return [const Color(0xFF00BCD4), const Color(0xFF0097A7)];
      case 'robin':
        return [const Color(0xFFFF9800), const Color(0xFFF57C00)];
      default:
        return [const Color(0xFF9E9E9E), const Color(0xFF616161)];
    }
  }

  IconData _getBirdIcon(String birdName) {
    switch (birdName.toLowerCase()) {
      case 'flamingo':
        return Icons.water_drop;
      case 'blue jay':
        return Icons.pets;
      case 'eagle':
        return Icons.pets;
      case 'hummingbird':
        return Icons.flutter_dash;
      case 'peacock':
        return Icons.favorite;
      case 'robin':
        return Icons.circle;
      default:
        return Icons.photo_camera;
    }
  }
}
