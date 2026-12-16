import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class LibraryScreen extends StatefulWidget {
  final AppDataStore store;

  const LibraryScreen({super.key, required this.store});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _query = '';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Notes', 'Flashcards', 'Quizzes', 'Favorites'];
    final items = widget.store.items.where((item) {
      final matchesQuery =
          _query.isEmpty ||
          item.title.toLowerCase().contains(_query.toLowerCase()) ||
          item.category.toLowerCase().contains(_query.toLowerCase());
      if (!matchesQuery) return false;
      if (_filter == 'Notes') return item.type == StudyItemType.note;
      if (_filter == 'Flashcards') return item.type == StudyItemType.flashcards;
      if (_filter == 'Quizzes') return item.type == StudyItemType.quiz;
      if (_filter == 'Favorites') return item.isFavorite;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Study Library')),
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
            child: items.isEmpty
                ? const Center(
                    child: Text('No matching study materials found.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (_, idx) {
                      final item = items[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('${item.category} • ${item.date}'),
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
