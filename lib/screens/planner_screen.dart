import 'dart:async';

import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

class PlannerScreen extends StatefulWidget {
  final AppDataStore store;

  const PlannerScreen({super.key, required this.store});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final TextEditingController _taskController = TextEditingController();
  int _selectedMinutes = 25;
  int _remainingSeconds = 25 * 60;
  Timer? _timer;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    _taskController.dispose();
    super.dispose();
  }

  void _setMode(int mins) {
    _timer?.cancel();
    setState(() {
      _running = false;
      _selectedMinutes = mins;
      _remainingSeconds = mins * 60;
    });
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _running = false;
          _remainingSeconds = _selectedMinutes * 60;
          if (_selectedMinutes == 25) {
            widget.store.pomodoroSessions++;
            widget.store.pomodoroMinutes += 25;
          }
        });
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  void _addTask() {
    final text = _taskController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      widget.store.tasks.insert(
        0,
        StudyTaskItem(
          id: 'task_${DateTime.now().millisecondsSinceEpoch}',
          title: text,
          tag: 'Study',
        ),
      );
      _taskController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    final doneCount = widget.store.tasks.where((t) => t.done).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Study Planner')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Focus 25m'),
                          selected: _selectedMinutes == 25,
                          onSelected: (_) => _setMode(25),
                        ),
                        ChoiceChip(
                          label: const Text('Short 5m'),
                          selected: _selectedMinutes == 5,
                          onSelected: (_) => _setMode(5),
                        ),
                        ChoiceChip(
                          label: const Text('Long 15m'),
                          selected: _selectedMinutes == 15,
                          onSelected: (_) => _setMode(15),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$mins:$secs',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            onPressed: _toggleTimer,
                            icon: Icon(
                              _running
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(_running ? 'Pause' : 'Start Focus'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          onPressed: () => _setMode(_selectedMinutes),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sessions: ${widget.store.pomodoroSessions} • Focus Today: ${widget.store.pomodoroMinutes}m',
                      style: const TextStyle(
                        color: AppTheme.emeraldAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Revision Checklist',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Chip(
                  label: Text('$doneCount / ${widget.store.tasks.length}'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(
                      hintText: 'Add a study goal...',
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
                  onPressed: _addTask,
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AsyncStateView(
              isEmpty: widget.store.tasks.isEmpty,
              emptyTitle: 'No study goals yet',
              emptySubtitle:
                  'Add a daily revision goal above to track your progress.',
              emptyIcon: Icons.checklist_rounded,
              child: Column(
                children: widget.store.tasks.map((task) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: CheckboxListTile(
                      value: task.done,
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        task.tag,
                        style: const TextStyle(fontSize: 12),
                      ),
                      secondary: IconButton(
                        tooltip: 'Remove task',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => setState(
                          () => widget.store.tasks.removeWhere(
                            (t) => t.id == task.id,
                          ),
                        ),
                      ),
                      onChanged: (v) => setState(() => task.done = v ?? false),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
