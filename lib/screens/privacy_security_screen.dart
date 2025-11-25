import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_profile_provider.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Security')),
      body: Consumer<UserProfileProvider>(
        builder: (context, profile, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: const Text('Share Location'),
              subtitle: const Text('Attach approximate location to sightings'),
              value: profile.shareLocation,
              onChanged: (v) => profile.setShareLocation(v),
            ),
            SwitchListTile(
              title: const Text('Enable Analytics'),
              subtitle: const Text('Allow anonymous usage statistics'),
              value: profile.analyticsEnabled,
              onChanged: (v) => profile.setAnalyticsEnabled(v),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('Preferences are stored locally.'),
            )
          ],
        ),
      ),
    );
  }
}
