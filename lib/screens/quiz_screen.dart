import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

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
        body: SafeArea(
          child: Center(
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
                      const Text(
                        'Great job reviewing your study material!',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: _restart,
                          child: const Text('Retake Quiz'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('AI Quiz')),
      body: SafeArea(
        child: AsyncStateView(
          isEmpty: _questions.isEmpty,
          emptyTitle: 'No quiz questions',
          emptySubtitle:
              'Generate a quiz from your notes to test your understanding.',
          emptyIcon: Icons.quiz_outlined,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              LinearProgressIndicator(
                value: (_qIndex + 1) / _questions.length,
                minHeight: 6,
                borderRadius: BorderRadius.circular(99),
              ),
              const SizedBox(height: 12),
              Text(
                'Question ${_qIndex + 1} of ${_questions.length}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(
                _questions[_qIndex].question,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(_questions[_qIndex].options.length, (idx) {
                final q = _questions[_qIndex];
                final isSelected = _selected == idx;
                final isCorrect = idx == q.correctIndex;
                Color? borderColor;
                if (_selected != null) {
                  if (isCorrect) borderColor = AppTheme.emeraldAccent;
                  if (isSelected && !isCorrect)
                    borderColor = AppTheme.roseAccent;
                }
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: borderColor ?? Theme.of(context).dividerColor,
                      width: borderColor != null ? 1.5 : 1,
                    ),
                  ),
                  child: ListTile(
                    minVerticalPadding: 14,
                    title: Text(
                      q.options[idx],
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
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
                      'Explanation: ${_questions[_qIndex].explanation}',
                      style: const TextStyle(height: 1.45),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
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
        ),
      ),
    );
  }
}
