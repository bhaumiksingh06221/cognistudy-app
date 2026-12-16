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
      subtitle: 'Overview, quick actions & recent study items',
      category: 'Core',
      icon: Icons.home_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'dashboard',
    ),
    GalleryPageItem(
      title: 'AI Notes',
      subtitle: 'Summarize text, Cornell notes, Q&A & Key Terms',
      category: 'AI Tools',
      icon: Icons.auto_awesome_rounded,
      accent: AppTheme.purpleAccent,
      routeKey: 'notes',
    ),
    GalleryPageItem(
      title: 'Flashcards',
      subtitle: 'Tap-to-flip active recall study decks',
      category: 'Revision',
      icon: Icons.style_rounded,
      accent: AppTheme.emeraldAccent,
      routeKey: 'flashcards',
    ),
    GalleryPageItem(
      title: 'AI Quiz',
      subtitle: 'Multiple-choice self-test with explanations',
      category: 'Revision',
      icon: Icons.quiz_rounded,
      accent: AppTheme.amberAccent,
      routeKey: 'quiz',
    ),
    GalleryPageItem(
      title: 'Mind Map',
      subtitle: 'Visual concept hierarchy & branch explorer',
      category: 'AI Tools',
      icon: Icons.account_tree_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'mindmap',
    ),
    GalleryPageItem(
      title: 'Study Planner',
      subtitle: 'Pomodoro focus timer & daily revision checklist',
      category: 'Productivity',
      icon: Icons.timer_rounded,
      accent: AppTheme.roseAccent,
      routeKey: 'planner',
    ),
    GalleryPageItem(
      title: 'Analytics',
      subtitle: 'Mastery readiness, focus minutes & breakdown',
      category: 'Productivity',
      icon: Icons.bar_chart_rounded,
      accent: AppTheme.emeraldAccent,
      routeKey: 'analytics',
    ),
    GalleryPageItem(
      title: 'Study Library',
      subtitle: 'Search, filter & star your saved materials',
      category: 'Core',
      icon: Icons.library_books_rounded,
      accent: AppTheme.purpleAccent,
      routeKey: 'library',
    ),
    GalleryPageItem(
      title: 'AI Tutor Chat',
      subtitle: 'Ask questions & get instant study explanations',
      category: 'AI Tools',
      icon: Icons.chat_bubble_rounded,
      accent: AppTheme.cyanAccent,
      routeKey: 'assistant',
    ),
    GalleryPageItem(
      title: 'Profile & API',
      subtitle: 'Student profile, Gemini API key & theme',
      category: 'Account',
      icon: Icons.person_rounded,
      accent: AppTheme.amberAccent,
      routeKey: 'profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final categories = [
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
        title: const Text('Android Pages Gallery'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text('${filtered.length} Pages'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final selected = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.96,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final page = filtered[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => widget.onOpenPage(page.routeKey),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: page.accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  page.icon,
                                  color: page.accent,
                                  size: 22,
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14,
                                color: Colors.grey.shade500,
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            page.title,
                            style: const TextStyle(
                              fontSize: 16,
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
                              color: Colors.grey.shade400,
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
            ),
          ),
        ],
      ),
    );
  }
}
