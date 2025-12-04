import 'package:flutter/material.dart';
import '../models/bird.dart';
import 'bird_description_screen.dart';

class BirdDetailScreen extends StatelessWidget {
  final Bird bird;
  // Single shared flamingo image.
  static const String _flamingoPath = 'assets/images/birds/flamingo1.jpg';

  const BirdDetailScreen({Key? key, required this.bird}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.primaryContainer,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onPrimaryContainer),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Bird Details',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: cs.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                )),
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: cs.onPrimaryContainer),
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
            _buildMainImage(context),
            const SizedBox(height: 20),
            _buildBirdInfoCard(context),
            const SizedBox(height: 20),
            _buildBirdDetailCard(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMainImage(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Network image from Firebase with asset fallback
          bird.mainImage.startsWith('http')
              ? Image.network(
                  bird.mainImage,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
                  errorBuilder: (context, _, __) => Image.asset(
                    _flamingoPath,
                    fit: BoxFit.cover,
                  ),
                )
              : Image.asset(
                  _flamingoPath,
                  fit: BoxFit.cover,
                ),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surface.withOpacity(0.65),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: cs.onSurface),
                      const SizedBox(width: 6),
                      Text(
                        bird.date,
                        style: TextStyle(color: cs.onSurface, fontSize: 12),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 14, color: cs.onSurface),
                      const SizedBox(width: 6),
                      Text(
                        bird.time,
                        style: TextStyle(color: cs.onSurface, fontSize: 12),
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
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bird Name
          Text(
            bird.name,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            bird.scientificName,
            style: TextStyle(
              fontSize: 14,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),

          // Gallery Images
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: bird.galleryImages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      _flamingoPath,
                      fit: BoxFit.cover,
                      width: 80,
                      height: 80,
                      errorBuilder: (context, _, __) => Container(
                        width: 80,
                        height: 80,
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
                          color: cs.onPrimaryContainer.withOpacity(0.7),
                          size: 40,
                        ),
                      ),
                    ),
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
                color: cs.surfaceContainerHighest.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.article_outlined,
                    color: cs.primary,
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
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: cs.onSurfaceVariant,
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
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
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
              color: cs.onSurfaceVariant,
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
