/// Import Flutter's Material Design widgets for UI components
import 'package:flutter/material.dart';

/// Import internationalization package for date/time formatting
import 'package:intl/intl.dart';

/// Import models representing data structures
import '../models/sighting.dart'; // Lightweight sighting from Firebase
import '../models/bird.dart'; // Full bird info with description

/// Import services that handle data fetching and business logic
import '../services/firestore_rest_sightings_service.dart'; // Firebase REST API calls
import '../services/bird_info_service.dart'; // Bird species information database

/// Import the detail screen to navigate to when user taps a sighting
import 'bird_detail_screen.dart';

/// BirdListScreen is the home screen of the app
/// 
/// Why StatefulWidget?
/// - We need to manage loading state for async data fetching
/// - Refresh functionality requires updating UI when data changes
/// - initState() lifecycle method needed to load data on screen creation
class BirdListScreen extends StatefulWidget {
  const BirdListScreen({Key? key}) : super(key: key);

  @override
  State<BirdListScreen> createState() => _BirdListScreenState();
}

/// Private state class that manages the BirdListScreen's dynamic data
class _BirdListScreenState extends State<BirdListScreen> {
  /// Future that holds the async operation to fetch sightings from Firebase
  /// Nullable because it starts as null before first load
  /// Used by FutureBuilder to track loading/error/success states
  Future<List<Sighting>>? _sightingsFuture;

  /// Path to fallback image when network image fails to load
  /// This is a local asset bundled with the app
  static const String _flamingoPath = 'assets/images/birds/flamingo1.jpg';

  /// Service instance that makes REST API calls to Firebase Firestore
  /// Initialized with our Firebase project ID
  final FirestoreRestSightingsService _rest =
      FirestoreRestSightingsService(projectId: 'bird-watcher-5477f');

  /// initState() runs once when widget is first created
  /// Perfect place to kick off initial data loading
  @override
  void initState() {
    super.initState(); // Always call super.initState() first
    _loadSightings(); // Start loading bird sightings
  }

  /// Initiates the async process to fetch all sightings from Firebase
  /// Wrapped in setState() so UI knows to rebuild when future completes
  void _loadSightings() {
    setState(() {
      // Assign new Future to trigger FutureBuilder rebuild
      _sightingsFuture = _rest.fetchAllSightingsAcrossTrips();
    });
  }

  /// Called when user taps refresh button
  /// Reloads data from Firebase to get latest sightings
  void _refresh() {
    _loadSightings();
  }

  /// Build method constructs the UI for the screen
  @override
  Widget build(BuildContext context) {
    // Get color scheme from current theme for consistent styling
    final cs = Theme.of(context).colorScheme;

    // Scaffold provides the basic Material Design structure (AppBar, body, etc.)
    return Scaffold(
      // Background color for the entire screen
      backgroundColor: cs.surface,

      // AppBar at top of screen with title and action buttons
      appBar: AppBar(
        elevation: 0, // Flat design, no shadow
        title: Text(
          'Bird Watcher',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: cs.onPrimaryContainer, // Text color that contrasts with AppBar
              ),
        ),
        // Action buttons on the right side of AppBar
        actions: [
          // Refresh button to reload data
          IconButton(
            icon: Icon(Icons.refresh, color: cs.onPrimaryContainer),
            onPressed: _refresh, // Call _refresh method when tapped
          ),
          // Settings button to navigate to settings screen
          IconButton(
            icon: Icon(Icons.settings_outlined, color: cs.onPrimaryContainer),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),

      // Body of the screen - shows loading, error, or data
      body: _sightingsFuture == null
          // If future is null, show loading spinner (shouldn't happen since initState loads data)
          ? Center(child: CircularProgressIndicator(color: cs.primary))
          // Otherwise, use FutureBuilder to handle async data states
          : FutureBuilder<List<Sighting>>(
              future: _sightingsFuture, // The async operation to watch
              // Builder callback runs every time future state changes
              builder: (context, snapshot) {
                // State 1: Still waiting for data
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator(color: cs.primary));
                }

                // State 2: Error occurred during data fetch
                if (snapshot.hasError) {
                  return Center(
                    child: Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Error icon
                            Icon(Icons.error_outline,
                                color: cs.error, size: 56),
                            const SizedBox(height: 12),
                            // Error title
                            Text('Error loading sightings',
                                style: TextStyle(
                                    color: cs.onSurface,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            // Error message details
                            SizedBox(
                              width: 260,
                              child: Text(
                                '${snapshot.error}', // Show actual error message
                                style: TextStyle(
                                    color: cs.onSurfaceVariant, fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Retry button to attempt loading again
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

                // State 3: Success - data loaded
                final sightings = snapshot.data ?? const []; // Get data or empty list

                // If no sightings found, show empty state message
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

                // Data exists - build grid of sighting cards
                return _buildSightingsGrid(sightings);
              },
            ),
    );
  }

  /// Builds a 2-column grid layout displaying all bird sightings
  /// 
  /// Parameters:
  /// - sightings: List of Sighting objects to display
  /// 
  /// Returns: Widget containing header and scrollable grid
  Widget _buildSightingsGrid(List<Sighting> sightings) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header text "My Sightings"
          const Text(
            'My Sightings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          // Count of total sightings
          Text(
            '${sightings.length} sightings',
            style: TextStyle(color: Colors.grey[400], fontSize: 14),
          ),
          const SizedBox(height: 20),
          // Expanded widget takes all remaining vertical space for scrolling
          Expanded(
            // GridView.builder creates a scrollable 2-column grid
            // Why builder? Lazy loading - only builds visible items for performance
            child: GridView.builder(
              // Grid layout configuration
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 columns
                crossAxisSpacing: 16, // Horizontal gap between cards
                mainAxisSpacing: 16, // Vertical gap between cards
                childAspectRatio: 0.75, // Width/height ratio (3:4 portrait cards)
              ),
              itemCount: sightings.length, // Total number of items to build
              // Builder called for each index
              itemBuilder: (context, index) {
                final s = sightings[index]; // Get sighting for this position
                return _buildSightingCard(context, s); // Build card widget
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a single sighting card with image, name, and location
  /// When tapped, navigates to detail screen with full bird information
  /// 
  /// Parameters:
  /// - context: BuildContext for navigation and theme access
  /// - s: Sighting object containing species, location, image, timestamp
  /// 
  /// Returns: GestureDetector wrapping the card for tap handling
  Widget _buildSightingCard(BuildContext context, Sighting s) {
    final cs = Theme.of(context).colorScheme;
    
    // GestureDetector wraps the card to detect taps
    return GestureDetector(
      // onTap defines what happens when user taps the card
      onTap: () {
        // Step 1: Get comprehensive bird information from local database
        // This enriches the basic sighting data with species details
        final birdInfo = BirdInfoService.instance.getBirdInfo(s.species);

        // Step 2: Build rich multi-section description
        // Combines database info with sighting-specific details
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

        // Step 3: Convert lightweight Sighting to full Bird object
        // Bird model has all fields needed by BirdDetailScreen
        final bird = Bird(
          name: s.species,
          scientificName: birdInfo.scientificName,
          location: s.location ?? 'Unknown',
          // Extract date from timestamp (YYYY-MM-DD format)
          date: s.timestamp?.toString().split(' ')[0] ??
              DateFormat('yyyy-MM-dd').format(DateTime.now()),
          // Extract time from timestamp (HH:mm format)
          time: s.timestamp != null
              ? DateFormat('HH:mm').format(s.timestamp!)
              : '00:00',
          mainImage: s.imageUrl ?? '', // Use network image or empty string
          galleryImages: [], // No gallery for sightings (only for detailed birds)
          description: description, // Full description built above
          species: [s.species], // Wrap in list for species field
          quantity: 1, // Default quantity
          weather: 'Unknown', // Sightings don't have weather data
        );

        // Step 4: Navigate to detail screen with enriched Bird object
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BirdDetailScreen(bird: bird),
          ),
        );
      },

      // Child of GestureDetector is the actual card UI
      child: Container(
        // Card styling
        decoration: BoxDecoration(
          color: cs.surface, // White background
          borderRadius: BorderRadius.circular(16), // Rounded corners
          // Subtle shadow for depth
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 4), // Shadow below card
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section (60% of card height)
            Expanded(
              flex: 3, // Takes 3 parts of 5 total (image is larger)
              child: ClipRRect(
                // Clip to rounded top corners only
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                // Conditional rendering based on image availability
                child: (s.imageUrl != null && s.imageUrl!.startsWith('http'))
                    // Case 1: Valid network image URL
                    ? Image.network(
                        s.imageUrl!,
                        fit: BoxFit.cover, // Fill entire space
                        // If network image fails, show fallback asset
                        errorBuilder: (_, __, ___) =>
                            Image.asset(_flamingoPath, fit: BoxFit.cover),
                      )
                    // Case 2: No network image, use local asset
                    : Image.asset(
                        _flamingoPath,
                        fit: BoxFit.cover,
                        // If asset also fails, show gradient with icon
                        errorBuilder: (_, __, ___) => Container(
                          decoration: BoxDecoration(
                            // Gradient based on bird species
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: _getBirdColors(s.species),
                            ),
                          ),
                          child: Center(
                            // Icon based on bird species
                            child: Icon(_getBirdIcon(s.species),
                                size: 60, color: Colors.white),
                          ),
                        ),
                      ),
              ),
            ),

            // Info section (40% of card height)
            Expanded(
              flex: 2, // Takes 2 parts of 5 total (info is smaller)
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Bird species name
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.species,
                          style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                          maxLines: 1, // Single line only
                          overflow: TextOverflow.ellipsis, // Show ... if too long
                        ),
                      ],
                    ),
                    // Location with icon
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

  /// Returns gradient colors based on bird species
  /// Used as fallback when image fails to load
  /// 
  /// Design decision: Each species gets distinctive colors for easy recognition
  List<Color> _getBirdColors(String birdName) {
    switch (birdName.toLowerCase()) {
      case 'flamingo':
        return [const Color(0xFFFF6B9D), const Color(0xFFFF1744)]; // Pink
      case 'blue jay':
        return [const Color(0xFF2196F3), const Color(0xFF1976D2)]; // Blue
      case 'eagle':
        return [const Color(0xFF8D6E63), const Color(0xFF5D4037)]; // Brown
      case 'hummingbird':
        return [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]; // Green
      case 'peacock':
        return [const Color(0xFF00BCD4), const Color(0xFF0097A7)]; // Cyan
      case 'robin':
        return [const Color(0xFFFF9800), const Color(0xFFF57C00)]; // Orange
      default:
        return [const Color(0xFF9E9E9E), const Color(0xFF616161)]; // Grey
    }
  }

  /// Returns icon based on bird species
  /// Used as fallback when image fails to load
  /// 
  /// Design decision: Simple recognizable icons for each species
  IconData _getBirdIcon(String birdName) {
    switch (birdName.toLowerCase()) {
      case 'flamingo':
        return Icons.water_drop; // Flamingos live near water
      case 'blue jay':
        return Icons.pets; // Generic bird icon
      case 'eagle':
        return Icons.pets; // Generic bird icon
      case 'hummingbird':
        return Icons.flutter_dash; // Fast moving like hummingbird
      case 'peacock':
        return Icons.favorite; // Beautiful/loved bird
      case 'robin':
        return Icons.circle; // Round belly of robin
      default:
        return Icons.photo_camera; // Unknown bird = photo
    }
  }
}
