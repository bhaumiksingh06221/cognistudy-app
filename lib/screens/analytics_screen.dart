import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

class AnalyticsScreen extends StatelessWidget {
  final AppDataStore store;

  const AnalyticsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final total = store.items.length;
    final notes = store.items.where((i) => i.type == StudyItemType.note).length;
    final cards = store.items
        .where((i) => i.type == StudyItemType.flashcards)
        .length;
    final quizzes = store.items
        .where((i) => i.type == StudyItemType.quiz)
        .length;
    final maps = store.items
        .where((i) => i.type == StudyItemType.mindmap)
        .length;
    final mastery = (total * 20).clamp(0, 100);

    return Scaffold(
      appBar: AppBar(title: const Text('Study Analytics')),
      body: SafeArea(
        child: AsyncStateView(
          isEmpty: total == 0 && store.pomodoroMinutes == 0,
          emptyTitle: 'No study data yet',
          emptySubtitle: 'Summarize notes or complete a focus session to see your analytics.',
          emptyIcon: Icons.bar_chart_rounded,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Mastery',
                      value: '$mastery%',
                      color: AppTheme.cyanAccent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'Materials',
                      value: '$total',
                      color: AppTheme.purpleAccent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'Focus',
                      value: '${store.pomodoroMinutes}m',
                      color: AppTheme.emeraldAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Material Breakdown',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _BreakdownRow(
                        label: 'AI Notes',
                        count: notes,
                        total: total,
                        color: AppTheme.cyanAccent,
                      ),
                      _BreakdownRow(
                        label: 'Flashcards',
                        count: cards,
                        total: total,
                        color: AppTheme.purpleAccent,
                      ),
                      _BreakdownRow(
                        label: 'Quizzes',
                        count: quizzes,
                        total: total,
                        color: AppTheme.emeraldAccent,
                      ),
                      _BreakdownRow(
                        label: 'Mind Maps',
                        count: maps,
                        total: total,
                        color: AppTheme.amberAccent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _BreakdownRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('$count', style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: ratio,
            color: color,
            minHeight: 8,
            borderRadius: BorderRadius.circular(99),
          ),
        ],
      ),
    );
  }
}
