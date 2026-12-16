import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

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

  void _saveSettings() {
    final url = _backendCtrl.text.trim();
    final uri = Uri.tryParse(url);
    if (url.isNotEmpty &&
        (uri == null || !(uri.isScheme('https') || uri.isScheme('http')))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a valid http:// or https:// backend URL.',
          ),
        ),
      );
      return;
    }
    setState(() {
      widget.store.api.personalGeminiKey = _geminiKeyCtrl.text.trim();
      if (url.isNotEmpty) widget.store.api.backendUrl = url;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Settings saved!')));
  }

  @override
  Widget build(BuildContext context) {
    final hasCustomKey = (widget.store.api.personalGeminiKey ?? '')
        .trim()
        .isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          children: [
            const Card(
              child: ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: CircleAvatar(child: Text('ST')),
                title: Text(
                  'Student',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('CogniStudy AI Mobile'),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                title: const Text(
                  'Dark Mode',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Switch between light & dark appearance'),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Gemini API Key (Optional)',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            hasCustomKey ? 'Custom Key' : 'Local Fallback',
                          ),
                          backgroundColor:
                              (hasCustomKey
                                      ? AppTheme.emeraldAccent
                                      : AppTheme.cyanAccent)
                                  .withValues(alpha: 0.14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'If the server key hits a 403/quota limit, add your own Google AI Studio key.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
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
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Backend API URL',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            onPressed: _saveSettings,
                            child: const Text('Save Settings'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          onPressed: () {
                            _geminiKeyCtrl.clear();
                            setState(
                              () => widget.store.api.personalGeminiKey = null,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Personal Gemini key cleared.'),
                              ),
                            );
                          },
                          child: const Text('Clear'),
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
}
