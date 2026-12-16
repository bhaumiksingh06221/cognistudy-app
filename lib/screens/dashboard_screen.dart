import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  final AppDataStore store;
  final void Function(String routeKey) onNavigate;

  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final totalItems = store.items.length;
    final favorites = store.items.where((i) => i.isFavorite).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CogniStudy AI'),
        actions: [
          IconButton(
            tooltip: 'Pages Gallery',
            icon: const Icon(Icons.grid_view_rounded),
            onPressed: () => onNavigate('gallery'),
          ),
          IconButton(
            tooltip: 'AI Tutor',
            icon: const Icon(
              Icons.auto_awesome_rounded,
              color: AppTheme.purpleAccent,
            ),
            onPressed: () => onNavigate('assistant'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome back, Student 👋',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'You have $totalItems study materials and $favorites starred favorites ready for revision.',
                    style: TextStyle(color: Colors.grey.shade400, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => onNavigate('notes'),
                          icon: const Icon(Icons.edit_note_rounded),
                          label: const Text('Summarize Notes'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => onNavigate('gallery'),
                          icon: const Icon(Icons.apps_rounded),
                          label: const Text('All Pages'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Quick Study Tools',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: [
              _QuickToolCard(
                title: 'Flashcards',
                icon: Icons.style_rounded,
                color: AppTheme.emeraldAccent,
                onTap: () => onNavigate('flashcards'),
              ),
              _QuickToolCard(
                title: 'Self-Test Quiz',
                icon: Icons.quiz_rounded,
                color: AppTheme.amberAccent,
                onTap: () => onNavigate('quiz'),
              ),
              _QuickToolCard(
                title: 'Focus Timer',
                icon: Icons.timer_rounded,
                color: AppTheme.roseAccent,
                onTap: () => onNavigate('planner'),
              ),
              _QuickToolCard(
                title: 'Analytics',
                icon: Icons.bar_chart_rounded,
                color: AppTheme.cyanAccent,
                onTap: () => onNavigate('analytics'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Recent Materials',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...store.items.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.cyanAccent.withValues(alpha: 0.14),
                  child: const Icon(
                    Icons.description_rounded,
                    color: AppTheme.cyanAccent,
                  ),
                ),
                title: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text('${item.category} • ${item.date}'),
                trailing: Text(
                  '${item.progress}%',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () => onNavigate('library'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickToolCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickToolCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 26),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
