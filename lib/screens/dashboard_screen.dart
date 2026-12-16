import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

class DashboardScreen extends StatefulWidget {
  final AppDataStore store;
  final void Function(String routeKey) onNavigate;

  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigate,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  void _openItemPreview(StudyItem item) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(item.category),
                  visualDensity: VisualDensity.compact,
                ),
                const Spacer(),
                Text(
                  item.date,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              item.content ??
                  'Open this ${item.type.name} in its dedicated study tool to review.',
              style: const TextStyle(height: 1.5),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onNavigate(
                    item.type == StudyItemType.note ? 'notes' : item.type.name,
                  );
                },
                child: const Text('Open in Study Tool'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.store.items;
    final favorites = items.where((i) => i.isFavorite).length;
    final unread = widget.store.notifications.where((n) => !n.read).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CogniStudy'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => widget.onNavigate('notifications'),
          ),
          IconButton(
            tooltip: 'History',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => widget.onNavigate('history'),
          ),
          IconButton(
            tooltip: 'All Pages',
            icon: const Icon(Icons.grid_view_rounded),
            onPressed: () => widget.onNavigate('gallery'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi, ${widget.store.userName}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${items.length} study items • $favorites starred',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: () => widget.onNavigate('editor'),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New Note'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: () => widget.onNavigate('gallery'),
                        child: const Text('Pages'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Study Tools',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _ToolPill(
                  title: 'Scanner',
                  icon: Icons.document_scanner_rounded,
                  color: AppTheme.cyanAccent,
                  onTap: () => widget.onNavigate('scanner'),
                ),
                _ToolPill(
                  title: 'Voice',
                  icon: Icons.mic_rounded,
                  color: AppTheme.roseAccent,
                  onTap: () => widget.onNavigate('voice'),
                ),
                _ToolPill(
                  title: 'Downloads',
                  icon: Icons.download_done_rounded,
                  color: AppTheme.emeraldAccent,
                  onTap: () => widget.onNavigate('downloads'),
                ),
                _ToolPill(
                  title: 'Flashcards',
                  icon: Icons.style_rounded,
                  color: AppTheme.emeraldAccent,
                  onTap: () => widget.onNavigate('flashcards'),
                ),
                _ToolPill(
                  title: 'Quiz',
                  icon: Icons.quiz_rounded,
                  color: AppTheme.amberAccent,
                  onTap: () => widget.onNavigate('quiz'),
                ),
                _ToolPill(
                  title: 'Mind Map',
                  icon: Icons.account_tree_rounded,
                  color: AppTheme.cyanAccent,
                  onTap: () => widget.onNavigate('mindmap'),
                ),
                _ToolPill(
                  title: 'Planner',
                  icon: Icons.timer_rounded,
                  color: AppTheme.roseAccent,
                  onTap: () => widget.onNavigate('planner'),
                ),
                _ToolPill(
                  title: 'Analytics',
                  icon: Icons.bar_chart_rounded,
                  color: AppTheme.purpleAccent,
                  onTap: () => widget.onNavigate('analytics'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Library',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => widget.onNavigate('library'),
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AsyncStateView(
            isEmpty: items.isEmpty,
            emptyTitle: 'No study items yet',
            emptySubtitle:
                'Tap "New Note" above to create your first offline note.',
            emptyIcon: Icons.note_add_rounded,
            child: Column(
              children: items.take(4).map((item) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.cyanAccent.withValues(
                        alpha: 0.12,
                      ),
                      child: const Icon(
                        Icons.description_rounded,
                        color: AppTheme.cyanAccent,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${item.category} • ${item.date}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _openItemPreview(item),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolPill extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ToolPill({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
