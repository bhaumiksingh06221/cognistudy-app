import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

class LibraryScreen extends StatefulWidget {
  final AppDataStore store;

  const LibraryScreen({super.key, required this.store});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _query = '';
  String _filter = 'All';

  void _openItemSheet(StudyItem item) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => Padding(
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
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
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
                  'Saved ${item.type.name} material (${item.progress}% complete).',
              style: const TextStyle(height: 1.5),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () {
                      setState(
                        () => widget.store.items.removeWhere(
                          (e) => e.id == item.id,
                        ),
                      );
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.roseAccent,
                    ),
                    label: const Text('Delete'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const filters = [
      'All',
      'Notes',
      'Flashcards',
      'Quizzes',
      'Mind Maps',
      'Favorites',
    ];
    final items = widget.store.items.where((item) {
      final matchesQuery =
          _query.isEmpty ||
          item.title.toLowerCase().contains(_query.toLowerCase()) ||
          item.category.toLowerCase().contains(_query.toLowerCase());
      if (!matchesQuery) return false;
      if (_filter == 'Notes') return item.type == StudyItemType.note;
      if (_filter == 'Flashcards') return item.type == StudyItemType.flashcards;
      if (_filter == 'Quizzes') return item.type == StudyItemType.quiz;
      if (_filter == 'Mind Maps') return item.type == StudyItemType.mindmap;
      if (_filter == 'Favorites') return item.isFavorite;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Project Library')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search notes, decks, quizzes...',
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = filters[i];
                return ChoiceChip(
                  label: Text(f),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: AsyncStateView(
              isEmpty: items.isEmpty,
              emptyTitle: 'No matching materials',
              emptySubtitle: 'Try clearing your search or switching filters.',
              emptyIcon: Icons.folder_off_rounded,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: items.length,
                itemBuilder: (_, idx) {
                  final item = items[idx];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${item.category} • ${item.date}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          item.isFavorite
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: item.isFavorite
                              ? AppTheme.amberAccent
                              : Colors.grey,
                        ),
                        onPressed: () {
                          final realIdx = widget.store.items.indexOf(item);
                          if (realIdx >= 0) {
                            setState(() {
                              widget.store.items[realIdx] = item.copyWith(
                                isFavorite: !item.isFavorite,
                              );
                            });
                          }
                        },
                      ),
                      onTap: () => _openItemSheet(item),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
