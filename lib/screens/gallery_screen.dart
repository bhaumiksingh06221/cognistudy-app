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
      title: 'Dashboard',
      subtitle: 'Overview, quick actions & recent library',
      category: 'Core',
      icon: Icons.home_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'dashboard',
    ),
    GalleryPageItem(
      title: 'AI Notes',
      subtitle: 'Summarize, Cornell, Q&A & Key Terms',
      category: 'AI Tools',
      icon: Icons.auto_awesome_rounded,
      accent: AppTheme.purpleAccent,
      routeKey: 'notes',
    ),
    GalleryPageItem(
      title: 'Flashcards',
      subtitle: 'Tap-to-flip active recall decks',
      category: 'Revision',
      icon: Icons.style_rounded,
      accent: AppTheme.emeraldAccent,
      routeKey: 'flashcards',
    ),
    GalleryPageItem(
      title: 'AI Quiz',
      subtitle: 'MCQ self-test with explanations',
      category: 'Revision',
      icon: Icons.quiz_rounded,
      accent: AppTheme.amberAccent,
      routeKey: 'quiz',
    ),
    GalleryPageItem(
      title: 'Mind Map',
      subtitle: 'Concept hierarchy & branch explorer',
      category: 'AI Tools',
      icon: Icons.account_tree_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'mindmap',
    ),
    GalleryPageItem(
      title: 'Study Planner',
      subtitle: 'Pomodoro timer & daily checklist',
      category: 'Productivity',
      icon: Icons.timer_rounded,
      accent: AppTheme.roseAccent,
      routeKey: 'planner',
    ),
    GalleryPageItem(
      title: 'Analytics',
      subtitle: 'Mastery, focus minutes & breakdown',
      category: 'Productivity',
      icon: Icons.bar_chart_rounded,
      accent: AppTheme.emeraldAccent,
      routeKey: 'analytics',
    ),
    GalleryPageItem(
      title: 'Project Library',
      subtitle: 'Search, filter & star saved notes',
      category: 'Core',
      icon: Icons.folder_copy_rounded,
      accent: AppTheme.purpleAccent,
      routeKey: 'library',
    ),
    GalleryPageItem(
      title: 'AI Tutor Chat',
      subtitle: 'Ask questions & get instant help',
      category: 'AI Tools',
      icon: Icons.chat_bubble_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'assistant',
    ),
    GalleryPageItem(
      title: 'Profile & API',
      subtitle: 'Theme, Gemini key & backend URL',
      category: 'Account',
      icon: Icons.person_rounded,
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
