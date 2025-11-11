import 'package:flutter/material.dart';
import '../models/bird.dart';
import 'bird_description_screen.dart';

class BirdDetailScreen extends StatelessWidget {
  final Bird bird;

  const BirdDetailScreen({Key? key, required this.bird}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C2C2C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Bird Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Bird Image
            _buildMainImage(),
            const SizedBox(height: 20),

            // Bird Info Card
            _buildBirdInfoCard(context),
            const SizedBox(height: 20),

            // Bird Detail Card
            _buildBirdDetailCard(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMainImage() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _getBirdColors(bird.name),
        ),
      ),
      child: Stack(
        children: [
          // Bird Icon
          Center(
            child: Icon(
              _getBirdIcon(bird.name),
              size: 120,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          // Overlay info
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 14, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        bird.date,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 14, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        bird.time,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBirdInfoCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bird Name
          Text(
            bird.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            bird.scientificName,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 20),

          // Gallery Images
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              itemBuilder: (context, index) {
                return Container(
                  width: 80,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _getBirdColors(bird.name),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getBirdIcon(bird.name),
                    color: Colors.white.withOpacity(0.7),
                    size: 40,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Description Button
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BirdDescriptionScreen(bird: bird),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.article_outlined,
                    color: Colors.grey[700],
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Read more about ${bird.name}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey[400],
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBirdDetailCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            bird.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            bird.scientificName,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 20),

          // Date and Time
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Colors.black54),
              const SizedBox(width: 8),
              Text(
                bird.date,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(width: 20),
              Text(
                bird.time,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Location
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.black54),
              const SizedBox(width: 8),
              Text(
                bird.location,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const Spacer(),
              ...bird.species.take(3).map((s) => Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: Colors.grey[400],
                    ),
                  )),
              if (bird.species.length > 3)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    '+${bird.species.length - 3}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Species and Quantity
          Row(
            children: [
              Expanded(
                child: _buildInfoItem('Species', bird.species.first),
              ),
              Expanded(
                child: _buildInfoItem('Quantity', bird.quantity.toString()),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Weather
          _buildInfoItem('Weather', bird.weather),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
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
