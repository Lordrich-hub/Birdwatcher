import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final faqs = const [
      ['How to add a sighting?', 'Feature coming soon.'],
      ['Edit profile?', 'Tap avatar or Account settings.'],
      ['Why one image?', 'Using placeholder flamingo for all birds.'],
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: ListView.builder(
        itemCount: faqs.length,
        itemBuilder: (c, i) => ExpansionTile(
          title: Text(faqs[i][0]),
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(faqs[i][1]),
            )
          ],
        ),
      ),
    );
  }
}
