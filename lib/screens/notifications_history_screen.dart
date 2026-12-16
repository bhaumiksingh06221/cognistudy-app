import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

class NotificationsScreen extends StatefulWidget {
  final AppDataStore store;

  const NotificationsScreen({super.key, required this.store});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final list = widget.store.notifications;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => setState(() {
              for (final n in list) {
                n.read = true;
              }
            }),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncStateView(
          isEmpty: list.isEmpty,
          emptyTitle: 'All caught up',
          emptySubtitle: 'Study reminders and sync updates appear here.',
          emptyIcon: Icons.notifications_none_rounded,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, idx) {
              final n = list[idx];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                    n.read
                        ? Icons.notifications_none_rounded
                        : Icons.notifications_active_rounded,
                    color: n.read ? Colors.grey : AppTheme.cyanAccent,
                  ),
                  title: Text(
                    n.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${n.message}\n${n.time}'),
                  isThreeLine: true,
                  onTap: () => setState(() => n.read = true),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  final AppDataStore store;

  const HistoryScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final list = store.history;
    return Scaffold(
      appBar: AppBar(title: const Text('Study History')),
      body: SafeArea(
        child: AsyncStateView(
          isEmpty: list.isEmpty,
          emptyTitle: 'No activity yet',
          emptySubtitle:
              'Your summarized notes, quizzes, and focus sessions appear here.',
          emptyIcon: Icons.history_rounded,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, idx) {
              final h = list[idx];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.history_rounded),
                  ),
                  title: Text(
                    h.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${h.type} • ${h.date}'),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
