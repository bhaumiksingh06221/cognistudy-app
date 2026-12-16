import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../theme/app_theme.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final List<QuizQuestionItem> _questions = const [
    QuizQuestionItem(
      question: 'Which stage of cellular respiration produces the most ATP?',
      options: [
        'Glycolysis',
        'Citric Acid Cycle',
        'Oxidative Phosphorylation',
        'Fermentation',
      ],
      correctIndex: 2,
      explanation: 'Oxidative phosphorylation generates ~30-34 ATP using the electron transport chain and ATP synthase.',
    ),
    QuizQuestionItem(
      question: 'Which CPU scheduling algorithm uses a fixed time quantum?',
      options: ['FCFS', 'Round Robin', 'Shortest Job Next', 'Priority'],
      correctIndex: 1,
      explanation: 'Round Robin assigns each ready process a fixed time slice (quantum) in cyclic order.',
    ),
  ];

  int _qIndex = 0;
  int? _selected;
  int _score = 0;
  bool _finished = false;

  void _selectOption(int idx) {
    if (_selected != null) return;
    setState(() {
      _selected = idx;
      if (idx == _questions[_qIndex].correctIndex) _score++;
    });
  }

  void _nextQuestion() {
    if (_qIndex + 1 >= _questions.length) {
      setState(() => _finished = true);
    } else {
      setState(() {
        _qIndex++;
        _selected = null;
      });
    }
  }

  void _restart() {
    setState(() {
      _qIndex = 0;
      _selected = null;
      _score = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Complete')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 54,
                      color: AppTheme.amberAccent,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Score: $_score / ${_questions.length}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Great job reviewing your study material!'),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _restart,
                      child: const Text('Retake Quiz'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final q = _questions[_qIndex];
    return Scaffold(
      appBar: AppBar(title: const Text('AI Self-Test Quiz')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: (_qIndex + 1) / _questions.length,
            borderRadius: BorderRadius.circular(99),
          ),
          const SizedBox(height: 14),
          Text(
            'Question ${_qIndex + 1} of ${_questions.length}',
            style: TextStyle(color: Colors.grey.shade400),
          ),
          const SizedBox(height: 8),
          Text(
            q.question,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(q.options.length, (idx) {
            final isSelected = _selected == idx;
            final isCorrect = idx == q.correctIndex;
            Color? borderColor;
            if (_selected != null) {
              if (isCorrect) borderColor = AppTheme.emeraldAccent;
              if (isSelected && !isCorrect) borderColor = AppTheme.roseAccent;
            }
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: borderColor ?? AppTheme.borderDark,
                  width: borderColor != null ? 1.5 : 1,
                ),
              ),
              child: ListTile(
                title: Text(q.options[idx]),
                onTap: () => _selectOption(idx),
              ),
            );
          }),
          if (_selected != null) ...[
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Explanation: ${q.explanation}',
                  style: const TextStyle(height: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _nextQuestion,
              child: Text(
                _qIndex + 1 >= _questions.length
                    ? 'Finish Quiz'
                    : 'Next Question',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
