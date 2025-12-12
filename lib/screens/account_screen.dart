/// Import Flutter's Material Design widgets for UI components
import 'package:flutter/material.dart';

/// Import Provider package for state management
/// Allows widgets to listen to UserProfileProvider changes
import 'package:provider/provider.dart';

/// Import the user profile state provider
import '../providers/user_profile_provider.dart';

/// AccountScreen allows users to view and edit their profile information
/// 
/// Why StatelessWidget?
/// - The screen itself doesn't manage state (profile data lives in Provider)
/// - Consumer widgets handle rebuilding when profile changes
/// - Simpler than StatefulWidget when state is managed externally
class AccountScreen extends StatelessWidget {
  const AccountScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get color scheme from theme for consistent styling
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface, // Page background color

      // AppBar with back button and title
      appBar: AppBar(
        elevation: 1, // Slight shadow for depth
        // Custom back button
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context), // Return to previous screen
        ),
        // Page title
        title: const Text(
          'Account',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Body with scrollable content
      // SingleChildScrollView allows scrolling if content exceeds screen height
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ========== Profile Information Section ==========
              // Section header
              const Text(
                'Profile Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 12),

              // Card containing profile fields
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    // Name field with Consumer for reactive updates
                    // Consumer rebuilds only this widget when UserProfileProvider changes
                    Consumer<UserProfileProvider>(
                      builder: (context, profile, _) => _buildAccountItem(
                          'Name', // Field label
                          profile.displayName, // Current value from provider
                          // Callback when tapped - opens edit dialog
                          () => _editField(
                              context,
                              profile,
                              'Name',
                              profile.displayName,
                              profile.setDisplayName)), // Method to update provider
                    ),
                    _buildDivider(), // Visual separator between fields

                    // Email field with Consumer
                    Consumer<UserProfileProvider>(
                      builder: (context, profile, _) => _buildAccountItem(
                          'Email',
                          profile.email,
                          () => _editField(context, profile, 'Email',
                              profile.email, profile.setEmail)),
                    ),
                    _buildDivider(),

                    // Phone field (not editable yet - empty callback)
                    _buildAccountItem('Phone', '+1 234 567 8900', () {}),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ========== Security Section ==========
              // Section header
              const Text(
                'Security',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 12),

              // Card containing security options
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    // Change Password option (not implemented - empty callback)
                    _buildAccountItem('Change Password', '', () {}),
                    _buildDivider(),

                    // Two-Factor Authentication option (not implemented)
                    _buildAccountItem('Two-Factor Authentication', '', () {}),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ========== Delete Account Button ==========
              // Destructive action placed at bottom
              Center(
                child: TextButton(
                  onPressed: () {}, // Not implemented yet
                  child: const Text(
                    'Delete Account',
                    style: TextStyle(
                      color: Color(0xFFFF6B6B), // Red to indicate danger
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a single account item row with title, value, and chevron
  /// 
  /// Parameters:
  /// - title: The field label (e.g., "Name", "Email")
  /// - value: The current value to display (empty for action-only items)
  /// - onTap: Callback when user taps this item
  /// 
  /// Returns: InkWell widget with ripple effect on tap
  Widget _buildAccountItem(String title, String value, VoidCallback onTap) {
    // InkWell provides Material Design ripple effect on tap
    return InkWell(
      onTap: onTap, // Call provided callback when tapped
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            // Left side: Title and value
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Field title
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  // Only show value if it exists (not empty)
                  if (value.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Right side: Chevron indicating item is tappable
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a horizontal divider line between account items
  /// 
  /// Visual separator for list items
  /// Indented from edges for cleaner look
  Widget _buildDivider() {
    return Divider(
      height: 1, // Thin line
      indent: 16, // Left padding
      endIndent: 16, // Right padding
      color: Colors.grey[300], // Light grey color
    );
  }

  /// Shows a dialog to edit a profile field
  /// 
  /// Parameters:
  /// - context: BuildContext for showing dialog
  /// - profile: UserProfileProvider instance for saving
  /// - label: Field name to display in dialog title (e.g., "Name")
  /// - initial: Current value to pre-fill in text field
  /// - saver: Function to call when saving (e.g., profile.setDisplayName)
  /// 
  /// Process:
  /// 1. Create TextEditingController with initial value
  /// 2. Show AlertDialog with TextField
  /// 3. If user clicks Save, call saver function with new value
  /// 4. Provider will save to SharedPreferences and notify listeners
  Future<void> _editField(BuildContext context, UserProfileProvider profile,
      String label, String initial, Future<void> Function(String) saver) async {
    // Create controller with current value pre-filled
    final controller = TextEditingController(text: initial);

    // Show dialog and wait for result (string or null if cancelled)
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        // Dialog title (e.g., "Edit Name")
        title: Text('Edit $label'),

        // Text field for entering new value
        content: TextField(
          controller: controller,
          autofocus: true, // Automatically focus for faster editing
        ),

        // Action buttons at bottom of dialog
        actions: [
          // Cancel button - closes dialog without saving
          TextButton(
              onPressed: () => Navigator.pop(context), // Pop with null result
              child: const Text('Cancel')),

          // Save button - closes dialog and returns entered text
          FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );

    // If user clicked Save (result is not null) and entered non-empty text
    if (result != null && result.isNotEmpty) {
      // Call the saver function (e.g., profile.setDisplayName)
      // This updates the provider, saves to SharedPreferences, and notifies listeners
      await saver(result);
    }
  }
}
