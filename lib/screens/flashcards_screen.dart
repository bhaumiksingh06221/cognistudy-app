import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../theme/app_theme.dart';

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
    final card = _cards[_index];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Recall Flashcards'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                'Mastered: $_knownCount',
                style: const TextStyle(
                  color: AppTheme.emeraldAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_index + 1) / _cards.length,
              borderRadius: BorderRadius.circular(99),
            ),
            const SizedBox(height: 10),
            Text(
              'Card ${_index + 1} of ${_cards.length}',
              style: TextStyle(color: Colors.grey.shade400),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _flipped = !_flipped),
                child: Card(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Chip(
                          label: Text(_flipped ? 'ANSWER' : 'QUESTION'),
                          backgroundColor:
                              (_flipped
                                      ? AppTheme.emeraldAccent
                                      : AppTheme.cyanAccent)
                                  .withValues(alpha: 0.16),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _flipped ? card.answer : card.question,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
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
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _next(markKnown: false),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Review Again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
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
    );
  }
}
