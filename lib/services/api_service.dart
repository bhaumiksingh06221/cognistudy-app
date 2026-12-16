import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/study_models.dart';

class StudyApiService {
  String backendUrl;
  String? personalGeminiKey;
  String lastEngineUsed = 'Smart Local Engine';

  StudyApiService({
    this.backendUrl = 'http://10.0.2.2:3000',
    this.personalGeminiKey,
  });

  Map<String, String> _headers() {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (personalGeminiKey != null && personalGeminiKey!.trim().isNotEmpty) {
      headers['x-gemini-api-key'] = personalGeminiKey!.trim();
    }
    return headers;
  }

  Future<String> summarizeNotes({
    required String text,
    String length = 'medium',
    String difficulty = 'intermediate',
    String style = 'detailed',
    String focus = 'standard',
    bool includeQuestions = false,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$backendUrl/api/summarize'),
            headers: _headers(),
            body: jsonEncode({
              'text': text,
              'length': length,
              'difficulty': difficulty,
              'style': style,
              'focus': focus,
              'includeQuestions': includeQuestions,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final summary = data['summary']?.toString().trim();
        if (summary != null && summary.isNotEmpty) {
          lastEngineUsed = 'Gemini AI';
          return summary;
        }
      }
    } catch (_) {
      // Fall through to Smart Local Engine
    }

    lastEngineUsed = 'Smart Local Engine';
    return _synthesizeLocalSummary(
      text: text,
      focus: focus,
      style: style,
      includeQuestions: includeQuestions,
    );
  }

  Future<String> chatWithTutor(String message, {String? context}) async {
    try {
      final res = await http
          .post(
            Uri.parse('$backendUrl/api/ai/chat'),
            headers: _headers(),
            body: jsonEncode({
              'message': message,
              if (context != null && context.trim().isNotEmpty)
                'context': context,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final reply = data['reply']?.toString().trim();
        if (reply != null && reply.isNotEmpty) {
          lastEngineUsed = 'Gemini AI';
          return reply;
        }
      }
    } catch (_) {
      // Fall through to Smart Local Engine
    }

    lastEngineUsed = 'Smart Local Engine';
    final clean = message.trim();
    if (RegExp(r'^(hi|hello|hey)\b', caseSensitive: false).hasMatch(clean)) {
      return 'Hi! I am CogniStudy AI. Ask me to explain a concept, summarize notes, or quiz you.';
    }
    return 'Here is a quick breakdown for "$clean":\n\n'
        '• Core Principle: Focus on the primary mechanism and key definitions.\n'
        '• Study Tip: Break this concept into cause -> effect steps and test yourself with flashcards.';
  }

  String _synthesizeLocalSummary({
    required String text,
    required String focus,
    required String style,
    required bool includeQuestions,
  }) {
    final sentences = text
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().length > 15)
        .toList();
    final selected = sentences.take(6).toList();
    if (selected.isEmpty) selected.add(text.trim());

    final buffer = StringBuffer();
    if (focus == 'cornell') {
      buffer.writeln('## Cornell Study Notes\n');
      buffer.writeln('### Cue Questions');
      for (var i = 0; i < selected.length && i < 3; i++) {
        buffer.writeln(
          '• Cue ${i + 1}: What explains "${selected[i].split(' ').take(5).join(' ')}..."?',
        );
      }
      buffer.writeln('\n### Detailed Notes');
      for (final s in selected) {
        buffer.writeln('• $s');
      }
      buffer.writeln('\n### Bottom-Line Summary');
      buffer.writeln(selected.take(2).join(' '));
    } else if (focus == 'qa') {
      buffer.writeln('## Q&A Study Guide\n');
      for (var i = 0; i < selected.length && i < 4; i++) {
        buffer.writeln('Q${i + 1}: Key concept #${i + 1}');
        buffer.writeln('A: ${selected[i]}\n');
      }
    } else if (focus == 'steps') {
      buffer.writeln('## Step-by-Step Breakdown\n');
      for (var i = 0; i < selected.length; i++) {
        buffer.writeln('${i + 1}. ${selected[i]}');
      }
    } else if (focus == 'terms') {
      buffer.writeln('## Key Terms & Takeaways\n');
      for (var i = 0; i < selected.length; i++) {
        buffer.writeln('• Point ${i + 1}: ${selected[i]}');
      }
    } else {
      buffer.writeln(
        style == 'cheatsheet'
            ? '## Exam Cheatsheet\n'
            : '## Executive Study Summary\n',
      );
      for (final s in selected) {
        buffer.writeln('• $s');
      }
    }

    if (includeQuestions) {
      buffer.writeln('\n### Self-Check Practice Questions');
      buffer.writeln('1. What is the main mechanism described in these notes?');
      buffer.writeln('2. Explain the key takeaway in your own words.');
      buffer.writeln(
        '3. Which concept requires deeper review before your exam?',
      );
    }
    return buffer.toString().trim();
  }
}

class AppDataStore {
  final StudyApiService api = StudyApiService();

  final List<StudyItem> items = [
    const StudyItem(
      id: 'n1',
      type: StudyItemType.note,
      title: 'Cellular Respiration & ATP Synthesis',
      category: 'Biology',
      date: 'Today',
      progress: 100,
      isFavorite: true,
      content: 'Glycolysis -> Krebs Cycle -> Oxidative Phosphorylation (~30-34 ATP).',
    ),
    const StudyItem(
      id: 'f1',
      type: StudyItemType.flashcards,
      title: 'Operating Systems Scheduling',
      category: 'Computer Science',
      date: 'Yesterday',
      progress: 80,
      isFavorite: true,
    ),
    const StudyItem(
      id: 'q1',
      type: StudyItemType.quiz,
      title: 'Industrial Revolution Self-Test',
      category: 'History',
      date: '2 days ago',
      progress: 90,
    ),
    const StudyItem(
      id: 'm1',
      type: StudyItemType.mindmap,
      title: 'Neural Networks Architecture',
      category: 'AI & ML',
      date: '3 days ago',
      progress: 70,
    ),
  ];

  final List<StudyTaskItem> tasks = [
    StudyTaskItem(
      id: 't1',
      title: 'Summarize Cellular Respiration notes',
      tag: 'Notes',
    ),
    StudyTaskItem(
      id: 't2',
      title: 'Review 10 OS Scheduling flashcards',
      tag: 'Flashcards',
    ),
    StudyTaskItem(
      id: 't3',
      title: 'Complete Industrial Revolution quiz',
      tag: 'Quiz',
    ),
  ];

  int pomodoroSessions = 2;
  int pomodoroMinutes = 50;
}
