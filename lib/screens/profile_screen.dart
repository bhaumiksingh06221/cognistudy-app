import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'downloads_screen.dart';
import 'info_pages_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AppDataStore store;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback? onLogout;

  const ProfileScreen({
    super.key,
    required this.store,
    required this.isDarkMode,
    required this.onThemeChanged,
    this.onLogout,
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

  void _saveApiSettings() {
    final url = _backendCtrl.text.trim();
    final uri = Uri.tryParse(url);
    if (url.isNotEmpty &&
        (uri == null || !(uri.isScheme('https') || uri.isScheme('http')))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid http:// or https:// URL.')),
      );
      return;
    }
    setState(() {
      widget.store.api.personalGeminiKey = _geminiKeyCtrl.text.trim();
      if (url.isNotEmpty) widget.store.api.backendUrl = url;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('API settings saved!')));
  }

  void _backupData() {
    final json = widget.store.exportBackupJson();
    Clipboard.setData(ClipboardData(text: json));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Local study backup JSON copied to clipboard!'),
      ),
    );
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
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  child: Text(
                    widget.store.userName.substring(0, 1).toUpperCase(),
                  ),
                ),
                title: Text(
                  widget.store.userName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${widget.store.userEmail}\n${widget.store.userCourse}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Edit Profile',
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () async {
                    final updated = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(store: widget.store),
                      ),
                    );
                    if (updated == true && mounted) setState(() {});
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text(
                      'Dark Mode',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text('Light, dark & system appearance'),
                    value: widget.isDarkMode,
                    onChanged: widget.onThemeChanged,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text(
                      'Haptic Feedback',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    value: widget.store.hapticFeedback,
                    onChanged: (v) =>
                        setState(() => widget.store.hapticFeedback = v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text(
                      'Biometric App Lock',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    value: widget.store.biometricLock,
                    onChanged: (v) =>
                        setState(() => widget.store.biometricLock = v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text(
                      'Local Study Reminders',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    value: widget.store.localReminders,
                    onChanged: (v) =>
                        setState(() => widget.store.localReminders = v),
                  ),
                ],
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
                            'Backend & Gemini API',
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
                    const SizedBox(height: 10),
                    TextField(
                      controller: _geminiKeyCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Gemini API Key (AIza...)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _backendCtrl,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Backend API URL',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            onPressed: _saveApiSettings,
                            child: const Text('Save API Settings'),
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
                          },
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.storage_rounded),
                    title: const Text('Storage & Downloads Manager'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DownloadsScreen(store: widget.store),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.backup_rounded),
                    title: const Text('Backup & Restore (Export JSON)'),
                    trailing: const Icon(Icons.copy_rounded, size: 18),
                    onTap: _backupData,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.help_outline_rounded),
                    title: const Text('Help & Support'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InfoDocumentScreen.help(),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded),
                    title: const Text('About Us'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InfoDocumentScreen.about(),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy Policy'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InfoDocumentScreen.privacy(),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Terms & Conditions'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InfoDocumentScreen.terms(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.onLogout != null) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: AppTheme.roseAccent,
                ),
                onPressed: widget.onLogout,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
