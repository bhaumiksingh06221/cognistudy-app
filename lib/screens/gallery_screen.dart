import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GalleryPageItem {
  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final Color accent;
  final String routeKey;

  const GalleryPageItem({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.accent,
    required this.routeKey,
  });
}

class GalleryScreen extends StatefulWidget {
  final void Function(String routeKey) onOpenPage;

  const GalleryScreen({super.key, required this.onOpenPage});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String _selectedCategory = 'All';

  static const List<GalleryPageItem> _pages = [
    GalleryPageItem(
      title: 'Home Dashboard',
      subtitle: 'Overview & quick actions',
      category: 'Core',
      icon: Icons.home_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'dashboard',
    ),
    GalleryPageItem(
      title: 'AI Notes',
      subtitle: 'Summarize, Cornell & Q&A',
      category: 'AI Tools',
      icon: Icons.auto_awesome_rounded,
      accent: AppTheme.purpleAccent,
      routeKey: 'notes',
    ),
    GalleryPageItem(
      title: 'Note Editor',
      subtitle: 'Create & edit offline notes',
      category: 'Core',
      icon: Icons.edit_document,
      accent: AppTheme.cyanAccent,
      routeKey: 'editor',
    ),
    GalleryPageItem(
      title: 'Project Library',
      subtitle: 'Search & filter materials',
      category: 'Core',
      icon: Icons.folder_copy_rounded,
      accent: AppTheme.purpleAccent,
      routeKey: 'library',
    ),
    GalleryPageItem(
      title: 'Downloads',
      subtitle: 'Offline files & storage',
      category: 'Core',
      icon: Icons.download_done_rounded,
      accent: AppTheme.emeraldAccent,
      routeKey: 'downloads',
    ),
    GalleryPageItem(
      title: 'Doc Scanner',
      subtitle: 'Scan notes with camera',
      category: 'Capture',
      icon: Icons.document_scanner_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'scanner',
    ),
    GalleryPageItem(
      title: 'Voice Recorder',
      subtitle: 'Record & voice-to-text',
      category: 'Capture',
      icon: Icons.mic_rounded,
      accent: AppTheme.roseAccent,
      routeKey: 'voice',
    ),
    GalleryPageItem(
      title: 'Flashcards',
      subtitle: 'Offline active recall',
      category: 'Revision',
      icon: Icons.style_rounded,
      accent: AppTheme.emeraldAccent,
      routeKey: 'flashcards',
    ),
    GalleryPageItem(
      title: 'Offline Quiz',
      subtitle: 'MCQ practice & scoring',
      category: 'Revision',
      icon: Icons.quiz_rounded,
      accent: AppTheme.amberAccent,
      routeKey: 'quiz',
    ),
    GalleryPageItem(
      title: 'Mind Map',
      subtitle: 'Concept branch explorer',
      category: 'AI Tools',
      icon: Icons.account_tree_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'mindmap',
    ),
    GalleryPageItem(
      title: 'Study Planner',
      subtitle: 'Pomodoro & daily tasks',
      category: 'Productivity',
      icon: Icons.timer_rounded,
      accent: AppTheme.roseAccent,
      routeKey: 'planner',
    ),
    GalleryPageItem(
      title: 'Study Analytics',
      subtitle: 'Mastery & focus stats',
      category: 'Productivity',
      icon: Icons.bar_chart_rounded,
      accent: AppTheme.emeraldAccent,
      routeKey: 'analytics',
    ),
    GalleryPageItem(
      title: 'Notifications',
      subtitle: 'Alerts & study reminders',
      category: 'Account',
      icon: Icons.notifications_rounded,
      accent: AppTheme.amberAccent,
      routeKey: 'notifications',
    ),
    GalleryPageItem(
      title: 'Study History',
      subtitle: 'Previous study sessions',
      category: 'Account',
      icon: Icons.history_rounded,
      accent: AppTheme.purpleAccent,
      routeKey: 'history',
    ),
    GalleryPageItem(
      title: 'AI Tutor Chat',
      subtitle: 'Ask study questions',
      category: 'AI Tools',
      icon: Icons.chat_bubble_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'assistant',
    ),
    GalleryPageItem(
      title: 'Profile & Settings',
      subtitle: 'Theme, security & backup',
      category: 'Account',
      icon: Icons.settings_rounded,
      accent: AppTheme.amberAccent,
      routeKey: 'profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    const categories = [
      'All',
      'Core',
      'AI Tools',
      'Capture',
      'Revision',
      'Productivity',
      'Account',
    ];
    final filtered = _selectedCategory == 'All'
        ? _pages
        : _pages.where((p) => p.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pages Gallery'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Chip(
              label: Text('${filtered.length} Pages'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 46,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final cat = categories[index];
                  return ChoiceChip(
                    label: Text(cat),
                    selected: cat == _selectedCategory,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 600 ? 3 : 2;
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, index) {
                      final page = filtered[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.pop(context);
                          widget.onOpenPage(page.routeKey);
                        },
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: page.accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    page.icon,
                                    color: page.accent,
                                    size: 22,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  page.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  page.subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
