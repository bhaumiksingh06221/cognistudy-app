import 'package:flutter/material.dart';

import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  final AppDataStore store;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const ProfileScreen({
    super.key,
    required this.store,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _backendCtrl;
  late final TextEditingController _geminiKeyCtrl;

  @override
  void initState() {
    super.initState();
    _backendCtrl = TextEditingController(text: widget.store.api.backendUrl);
    _geminiKeyCtrl = TextEditingController(
      text: widget.store.api.personalGeminiKey ?? '',
    );
  }

  @override
  void dispose() {
    _backendCtrl.dispose();
    _geminiKeyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('ST')),
              title: Text(
                'Student',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('CogniStudy AI Android Companion'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: const Text('Material 3 Obsidian Theme'),
              value: widget.isDarkMode,
              onChanged: widget.onThemeChanged,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Personal Gemini API Key (Optional)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'If the shared server key hits a 403/quota limit, enter your own Google AI Studio key.',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _geminiKeyCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Gemini API Key (AIza...)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _backendCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Backend API URL',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      FilledButton(
                        onPressed: () {
                          widget.store.api.personalGeminiKey = _geminiKeyCtrl
                              .text
                              .trim();
                          widget.store.api.backendUrl = _backendCtrl.text
                              .trim();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('API settings saved!'),
                            ),
                          );
                        },
                        child: const Text('Save Settings'),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: () {
                          _geminiKeyCtrl.clear();
                          widget.store.api.personalGeminiKey = null;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Personal Gemini key cleared.'),
                            ),
                          );
                        },
                        child: const Text('Clear Key'),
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
}
