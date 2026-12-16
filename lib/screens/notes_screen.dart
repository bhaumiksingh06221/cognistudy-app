import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/study_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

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
  String? _errorMessage;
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

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not generate summary right now. Tap Retry.';
      });
    }
  }

  void _openOptionsSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Summary Options',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedLength,
                  decoration: const InputDecoration(
                    labelText: 'Summary Length',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'short',
                      child: Text('Short (Quick Revision)'),
                    ),
                    DropdownMenuItem(
                      value: 'medium',
                      child: Text('Medium (Standard)'),
                    ),
                    DropdownMenuItem(
                      value: 'comprehensive',
                      child: Text('Comprehensive (Deep Dive)'),
                    ),
                  ],
                  onChanged: (v) {
                    setSheetState(() => _selectedLength = v ?? 'medium');
                    setState(() => _selectedLength = v ?? 'medium');
                  },
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include 3 Self-Check Questions'),
                  value: _includeQuestions,
                  onChanged: (v) {
                    setSheetState(() => _includeQuestions = v);
                    setState(() => _includeQuestions = v);
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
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
    const formats = [
      ('standard', 'Standard'),
      ('cornell', 'Cornell'),
      ('qa', 'Q&A'),
      ('terms', 'Key Terms'),
      ('steps', 'Steps'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Notes'),
        actions: [
          if (_inputController.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear input',
              icon: const Icon(Icons.clear_rounded),
              onPressed: () => setState(() => _inputController.clear()),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _samples.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: const Icon(Icons.auto_awesome, size: 15),
                    label: Text(e.key),
                    onPressed: () =>
                        setState(() => _inputController.text = e.value),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _inputController,
            maxLines: 5,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Paste lecture notes or study text...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: formats.map((f) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f.$2),
                    selected: _selectedFocus == f.$1,
                    onSelected: (_) => setState(() => _selectedFocus = f.$1),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: _openOptionsSheet,
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Options'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _isLoading ? null : _generate,
                  icon: const Icon(Icons.bolt_rounded),
                  label: Text(_isLoading ? 'Generating...' : 'Generate Notes'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AsyncStateView(
            isLoading: _isLoading,
            errorMessage: _errorMessage,
            isEmpty: _generatedSummary == null,
            emptyTitle: 'Your summary appears here',
            emptySubtitle:
                'Pick a sample or paste notes above, then tap Generate Notes.',
            emptyIcon: Icons.article_outlined,
            onRetry: _generate,
            child: _generatedSummary == null
                ? const SizedBox.shrink()
                : Card(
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
                                visualDensity: VisualDensity.compact,
                                avatar: const Icon(
                                  Icons.memory_rounded,
                                  size: 15,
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
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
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
                            style: const TextStyle(height: 1.55, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
