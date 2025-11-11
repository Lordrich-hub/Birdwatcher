import 'package:flutter/material.dart';
import '../models/bird.dart';
import '../services/firebase_service.dart';
import 'bird_detail_screen.dart';

class BirdListScreen extends StatefulWidget {
  const BirdListScreen({Key? key}) : super(key: key);

  @override
  State<BirdListScreen> createState() => _BirdListScreenState();
}

class _BirdListScreenState extends State<BirdListScreen> {
  late Future<List<Bird>> _birdsFuture;

  @override
  void initState() {
    super.initState();
    // Fetch birds from Firebase when screen loads
    // You can specify a trip ID or fetch all sightings
    _birdsFuture =
        FirebaseService.fetchSightingsFromTrip('5DpfAkHJdnCV10EIlel6');
    // Alternative: fetch all sightings from all trips
    // _birdsFuture = FirebaseService.fetchAllSightings();
  }

  void _refreshBirds() {
    setState(() {
      _birdsFuture =
          FirebaseService.fetchSightingsFromTrip('5DpfAkHJdnCV10EIlel6');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C2C2C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2C2C2C),
        elevation: 0,
        title: const Text(
          'Bird Watcher',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshBirds,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Bird>>(
        future: _birdsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 60,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading birds',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshBirds,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final birds = snapshot.data ?? [];

          if (birds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.search_off,
                    color: Colors.grey,
                    size: 60,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No bird sightings found',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pull down to refresh',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          return _buildBirdList(birds);
        },
      ),
    );
  }

  Widget _buildBirdList(List<Bird> birds) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Bird Sightings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${birds.length} birds spotted',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
            ),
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
              itemCount: birds.length,
              itemBuilder: (context, index) {
                final bird = birds[index];
                return _buildBirdCard(context, bird);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBirdCard(BuildContext context, Bird bird) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BirdDetailScreen(bird: bird),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF3C3C3C),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bird Image
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _getBirdColors(bird.name),
                  ),
                ),
                child: Center(
                  child: Icon(
                    _getBirdIcon(bird.name),
                    size: 60,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ),
            ),
            // Bird Info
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
                          bird.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bird.scientificName,
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            bird.location,
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 11,
                            ),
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
        return Icons.flight;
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
