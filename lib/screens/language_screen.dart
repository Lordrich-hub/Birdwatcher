import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_profile_provider.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});
  static const languages = {'en': 'English', 'es': 'Spanish', 'fr': 'French'};
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Language')),
      body: Consumer<UserProfileProvider>(
        builder: (context, profile, _) => ListView(
          children: languages.entries
              .map((e) => RadioListTile<String>(
                    title: Text(e.value),
                    value: e.key,
                    groupValue: profile.languageCode,
                    onChanged: (val) => profile.setLanguage(val!),
                  ))
              .toList(),
        ),
      ),
    );
  }
}
