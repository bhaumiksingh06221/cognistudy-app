import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  final List<FlashcardItem> _cards = const [
    FlashcardItem(
      question: 'Where does glycolysis occur and what is its net ATP yield?',
      answer: 'In the cytoplasm; it produces a net gain of 2 ATP and 2 NADH per glucose molecule.',
    ),
    FlashcardItem(
      question: 'What are the 4 Coffman conditions for CPU deadlock?',
      answer:
          'Mutual exclusion, hold and wait, no preemption, and circular wait.',
    ),
    FlashcardItem(
      question: 'What is the role of ATP synthase in mitochondria?',
      answer: 'It uses the proton gradient across the inner mitochondrial membrane to synthesize ATP.',
    ),
  ];

  int _index = 0;
  bool _flipped = false;
  int _knownCount = 0;

  void _next({required bool markKnown}) {
    setState(() {
      if (markKnown) _knownCount++;
      _flipped = false;
      _index = (_index + 1) % _cards.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcards'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Mastered: $_knownCount',
                style: const TextStyle(
                  color: AppTheme.emeraldAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncStateView(
          isEmpty: _cards.isEmpty,
          emptyTitle: 'No flashcards yet',
          emptySubtitle:
              'Generate flashcards from your AI Notes to start active recall.',
          emptyIcon: Icons.style_outlined,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (_index + 1) / _cards.length,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(99),
                ),
                const SizedBox(height: 10),
                Text(
                  'Card ${_index + 1} of ${_cards.length}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _flipped = !_flipped),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Card(
                        key: ValueKey('$_index-$_flipped'),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Chip(
                                label: Text(_flipped ? 'ANSWER' : 'QUESTION'),
                                visualDensity: VisualDensity.compact,
                                backgroundColor:
                                    (_flipped
                                            ? AppTheme.emeraldAccent
                                            : AppTheme.cyanAccent)
                                        .withValues(alpha: 0.14),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                _flipped
                                    ? _cards[_index].answer
                                    : _cards[_index].question,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w600,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Tap card to flip',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => _next(markKnown: false),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Review Again'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => _next(markKnown: true),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Got It'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
