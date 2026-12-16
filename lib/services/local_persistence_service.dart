import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/study_models.dart';

class LocalPersistenceService {
  static const String _kDarkMode = 'cogni_dark_mode';
  static const String _kBackendUrl = 'cogni_backend_url';
  static const String _kGeminiKey = 'cogni_gemini_key';
  static const String _kPomodoroSessions = 'cogni_pomo_sessions';
  static const String _kPomodoroMinutes = 'cogni_pomo_minutes';
  static const String _kTasks = 'cogni_tasks_v1';

  Future<void> savePreferences({
    bool? isDarkMode,
    String? backendUrl,
    String? geminiKey,
    int? pomodoroSessions,
    int? pomodoroMinutes,
    List<StudyTaskItem>? tasks,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (isDarkMode != null) await prefs.setBool(_kDarkMode, isDarkMode);
      if (backendUrl != null) await prefs.setString(_kBackendUrl, backendUrl);
      if (geminiKey != null) {
        if (geminiKey.isEmpty) {
          await prefs.remove(_kGeminiKey);
        } else {
          await prefs.setString(_kGeminiKey, geminiKey);
        }
      }
      if (pomodoroSessions != null)
        await prefs.setInt(_kPomodoroSessions, pomodoroSessions);
      if (pomodoroMinutes != null)
        await prefs.setInt(_kPomodoroMinutes, pomodoroMinutes);
      if (tasks != null) {
        final encoded = jsonEncode(
          tasks
              .map(
                (t) => {
                  'id': t.id,
                  'title': t.title,
                  'tag': t.tag,
                  'done': t.done,
                },
              )
              .toList(),
        );
        await prefs.setString(_kTasks, encoded);
      }
    } catch (_) {
      // Ignore storage errors in test/restricted environments
    }
  }

  Future<Map<String, dynamic>> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<StudyTaskItem>? tasks;
      final rawTasks = prefs.getString(_kTasks);
      if (rawTasks != null && rawTasks.isNotEmpty) {
        final list = jsonDecode(rawTasks) as List<dynamic>;
        tasks = list
            .map(
              (e) => StudyTaskItem(
                id: e['id']?.toString() ?? 't',
                title: e['title']?.toString() ?? '',
                tag: e['tag']?.toString() ?? 'Study',
                done: e['done'] == true,
              ),
            )
            .toList();
      }
      return {
        'isDarkMode': prefs.getBool(_kDarkMode),
        'backendUrl': prefs.getString(_kBackendUrl),
        'geminiKey': prefs.getString(_kGeminiKey),
        'pomodoroSessions': prefs.getInt(_kPomodoroSessions),
        'pomodoroMinutes': prefs.getInt(_kPomodoroMinutes),
        'tasks': tasks,
      };
    } catch (_) {
      return {};
    }
  }
}
