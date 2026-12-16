import 'package:flutter/material.dart';

import 'models/study_models.dart';
import 'screens/ai_assistant_sheet.dart';
import 'screens/analytics_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/flashcards_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/library_screen.dart';
import 'screens/mindmap_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quiz_screen.dart';
import 'services/api_service.dart';
import 'services/local_persistence_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CogniStudyApp());
}

class CogniStudyApp extends StatefulWidget {
  final bool startAuthenticated;

  const CogniStudyApp({super.key, this.startAuthenticated = false});

  @override
  State<CogniStudyApp> createState() => _CogniStudyAppState();
}

class _CogniStudyAppState extends State<CogniStudyApp> {
  final AppDataStore _store = AppDataStore();
  final LocalPersistenceService _persistence = LocalPersistenceService();
  bool _isDarkMode = false;
  late bool _isAuthenticated = widget.startAuthenticated;

  @override
  void initState() {
    super.initState();
    _restorePreferences();
  }

  Future<void> _restorePreferences() async {
    final data = await _persistence.loadPreferences();
    if (!mounted) return;
    setState(() {
      if (data['isDarkMode'] is bool) _isDarkMode = data['isDarkMode'] as bool;
      if (data['backendUrl'] is String &&
          (data['backendUrl'] as String).isNotEmpty) {
        _store.api.backendUrl = data['backendUrl'] as String;
      }
      if (data['geminiKey'] is String) {
        _store.api.personalGeminiKey = data['geminiKey'] as String;
      }
      if (data['pomodoroSessions'] is int)
        _store.pomodoroSessions = data['pomodoroSessions'] as int;
      if (data['pomodoroMinutes'] is int)
        _store.pomodoroMinutes = data['pomodoroMinutes'] as int;
      if (data['tasks'] is List<StudyTaskItem>) {
        final loaded = data['tasks'] as List<StudyTaskItem>;
        if (loaded.isNotEmpty) {
          _store.tasks
            ..clear()
            ..addAll(loaded);
        }
      }
    });
  }

  void _toggleTheme(bool dark) {
    setState(() => _isDarkMode = dark);
    _persistence.savePreferences(isDarkMode: dark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CogniStudy AI',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      darkTheme: AppTheme.darkTheme(),
      theme: AppTheme.lightTheme(),
      home: _isAuthenticated
          ? MainShell(
              store: _store,
              isDarkMode: _isDarkMode,
              onThemeChanged: _toggleTheme,
            )
          : AuthScreen(
              onAuthenticated: () => setState(() => _isAuthenticated = true),
            ),
    );
  }
}

class MainShell extends StatefulWidget {
  final AppDataStore store;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const MainShell({
    super.key,
    required this.store,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  void _navigateTo(String routeKey) {
    switch (routeKey) {
      case 'dashboard':
        setState(() => _tabIndex = 0);
        break;
      case 'notes':
        setState(() => _tabIndex = 1);
        break;
      case 'library':
        setState(() => _tabIndex = 2);
        break;
      case 'profile':
        setState(() => _tabIndex = 3);
        break;
      case 'gallery':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GalleryScreen(onOpenPage: _navigateTo),
          ),
        );
        break;
      case 'flashcards':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FlashcardsScreen()),
        );
        break;
      case 'quiz':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const QuizScreen()),
        );
        break;
      case 'mindmap':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MindMapScreen()),
        );
        break;
      case 'planner':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PlannerScreen(store: widget.store)),
        );
        break;
      case 'analytics':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AnalyticsScreen(store: widget.store),
          ),
        );
        break;
      case 'assistant':
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => AiAssistantSheet(store: widget.store),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(store: widget.store, onNavigate: _navigateTo),
      NotesScreen(store: widget.store),
      LibraryScreen(store: widget.store),
      ProfileScreen(
        store: widget.store,
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tabIndex, children: pages),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'AI Study Assistant',
        onPressed: () => _navigateTo('assistant'),
        child: const Icon(Icons.auto_awesome_rounded),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note_rounded),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_copy_outlined),
            selectedIcon: Icon(Icons.folder_copy_rounded),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
