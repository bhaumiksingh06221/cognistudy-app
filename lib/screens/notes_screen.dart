import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/study_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class NotesScreen extends StatefulWidget {
  final AppDataStore store;

  const NotesScreen({super.key, required this.store});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _inputController = TextEditingController();
  String _selectedFocus = 'standard';
  String _selectedLength = 'medium';
  bool _includeQuestions = false;
  bool _isLoading = false;
  String? _generatedSummary;

  static const Map<String, String> _samples = {
    'Biology': 'Cellular respiration converts glucose into ATP through glycolysis, the Krebs cycle, and oxidative phosphorylation in mitochondria, yielding 30-34 ATP molecules.',
    'OS & CPU': 'An Operating System schedules CPU processes using FCFS, SJN, or Round Robin, and manages virtual memory via paging to isolate process address spaces.',
    'History': 'The Industrial Revolution began in Great Britain in the late 18th century, driven by steam engines, mechanized textiles, and railways.',
  };

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final text = _inputController.text.trim();
    if (text.length < 20) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter at least 20 characters of study notes.'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final summary = await widget.store.api.summarizeNotes(
      text: text,
      length: _selectedLength,
      focus: _selectedFocus,
      includeQuestions: _includeQuestions,
    );
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _generatedSummary = summary;
    });
  }

  void _saveToLibrary() {
    if (_generatedSummary == null) return;
    widget.store.items.insert(
      0,
      StudyItem(
        id: 'note_${DateTime.now().millisecondsSinceEpoch}',
        type: StudyItemType.note,
        title: 'AI Summary (${_selectedFocus.toUpperCase()})',
        category: 'AI Notes',
        date: 'Just now',
        progress: 100,
        content: _generatedSummary,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to your Study Library!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formats = const [
      ('standard', 'Standard'),
      ('cornell', 'Cornell'),
      ('qa', 'Q&A'),
      ('terms', 'Key Terms'),
      ('steps', 'Steps'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('AI Notes Summarizer')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _samples.entries.map((e) {
              return ActionChip(
                avatar: const Icon(Icons.auto_awesome, size: 16),
                label: Text('Sample: ${e.key}'),
                onPressed: () =>
                    setState(() => _inputController.text = e.value),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _inputController,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText:
                  'Paste lecture notes, textbook paragraphs, or transcripts...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Output Format',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: formats.map((f) {
              return ChoiceChip(
                label: Text(f.$2),
                selected: _selectedFocus == f.$1,
                onSelected: (_) => setState(() => _selectedFocus = f.$1),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedLength,
                  decoration: const InputDecoration(labelText: 'Length'),
                  items: const [
                    DropdownMenuItem(value: 'short', child: Text('Short')),
                    DropdownMenuItem(value: 'medium', child: Text('Medium')),
                    DropdownMenuItem(
                      value: 'comprehensive',
                      child: Text('Deep Dive'),
                    ),
                  ],
                  onChanged: (v) =>
                      setState(() => _selectedLength = v ?? 'medium'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Self-Check Qs',
                    style: TextStyle(fontSize: 13),
                  ),
                  value: _includeQuestions,
                  onChanged: (v) => setState(() => _includeQuestions = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isLoading ? null : _generate,
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.bolt_rounded),
            label: Text(_isLoading ? 'Generating...' : 'Generate Notes'),
          ),
          if (_generatedSummary != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Chip(
                          label: Text(widget.store.api.lastEngineUsed),
                          avatar: const Icon(
                            Icons.memory_rounded,
                            size: 16,
                            color: AppTheme.cyanAccent,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Copy',
                              icon: const Icon(Icons.copy_rounded),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: _generatedSummary!),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Copied summary!'),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              tooltip: 'Save',
                              icon: const Icon(
                                Icons.bookmark_add_rounded,
                                color: AppTheme.emeraldAccent,
                              ),
                              onPressed: _saveToLibrary,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(),
                    SelectableText(
                      _generatedSummary!,
                      style: const TextStyle(height: 1.55, fontSize: 14.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
