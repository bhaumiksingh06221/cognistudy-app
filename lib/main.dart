import 'package:flutter/material.dart';

import 'models/study_models.dart';
import 'screens/ai_assistant_sheet.dart';
import 'screens/analytics_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/downloads_screen.dart';
import 'screens/flashcards_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/library_screen.dart';
import 'screens/mindmap_screen.dart';
import 'screens/note_editor_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/notifications_history_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/tools_screen.dart';
import 'services/api_service.dart';
import 'services/local_persistence_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CogniStudyApp());
}

class CogniStudyApp extends StatefulWidget {
  final bool startAuthenticated;
  final bool skipSplash;

  const CogniStudyApp({
    super.key,
    this.startAuthenticated = false,
    this.skipSplash = false,
  });

  @override
  State<CogniStudyApp> createState() => _CogniStudyAppState();
}

class _CogniStudyAppState extends State<CogniStudyApp> {
  final AppDataStore _store = AppDataStore();
  final LocalPersistenceService _persistence = LocalPersistenceService();
  bool _isDarkMode = false;
  late bool _showSplash = !widget.skipSplash;
  late bool _showOnboarding = !widget.skipSplash && !widget.startAuthenticated;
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

  Widget _buildHome() {
    if (_showSplash) {
      return SplashScreen(
        onFinished: () => setState(() => _showSplash = false),
      );
    }
    if (_showOnboarding) {
      return OnboardingScreen(
        onComplete: () => setState(() => _showOnboarding = false),
      );
    }
    if (!_isAuthenticated) {
      return AuthScreen(
        store: _store,
        onAuthenticated: () => setState(() => _isAuthenticated = true),
      );
    }
    return MainShell(
      store: _store,
      isDarkMode: _isDarkMode,
      onThemeChanged: _toggleTheme,
      onLogout: () => setState(() => _isAuthenticated = false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CogniStudy AI',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      darkTheme: AppTheme.darkTheme(),
      theme: AppTheme.lightTheme(),
      home: _buildHome(),
    );
  }
}

class MainShell extends StatefulWidget {
  final AppDataStore store;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLogout;

  const MainShell({
    super.key,
    required this.store,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.onLogout,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tabIndex = 0;

  void _openLeftSidebar() {
    _scaffoldKey.currentState?.openDrawer();
  }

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
      case 'editor':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoteEditorScreen(store: widget.store),
          ),
        );
        break;
      case 'downloads':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DownloadsScreen(store: widget.store),
          ),
        );
        break;
      case 'scanner':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ScannerVoiceScreen(store: widget.store, initialTab: 0),
          ),
        );
        break;
      case 'voice':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ScannerVoiceScreen(store: widget.store, initialTab: 1),
          ),
        );
        break;
      case 'notifications':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NotificationsScreen(store: widget.store),
          ),
        );
        break;
      case 'history':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => HistoryScreen(store: widget.store)),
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

  Widget _buildLeftSidebar(BuildContext context) {
    final items = [
      (Icons.home_rounded, 'Home', 'dashboard'),
      (Icons.auto_awesome_rounded, 'AI Notes', 'notes'),
      (Icons.edit_document, 'Note Editor', 'editor'),
      (Icons.folder_copy_rounded, 'Library', 'library'),
      (Icons.document_scanner_rounded, 'Doc Scanner', 'scanner'),
      (Icons.mic_rounded, 'Voice Notes', 'voice'),
      (Icons.style_rounded, 'Flashcards', 'flashcards'),
      (Icons.quiz_rounded, 'Offline Quiz', 'quiz'),
      (Icons.timer_rounded, 'Study Planner', 'planner'),
      (Icons.download_done_rounded, 'Downloads', 'downloads'),
      (Icons.bar_chart_rounded, 'Analytics', 'analytics'),
      (Icons.grid_view_rounded, 'All Pages', 'gallery'),
    ];

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.cyanAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppTheme.cyanAccent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'CogniStudy',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close Sidebar',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                itemCount: items.length,
                itemBuilder: (_, idx) {
                  final entry = items[idx];
                  return ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: Icon(entry.$1, size: 20),
                    title: Text(
                      entry.$2,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateTo(entry.$3);
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.person_rounded),
              title: Text(
                widget.store.userName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Account & Settings',
                style: TextStyle(fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(context);
                _navigateTo('profile');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        store: widget.store,
        onNavigate: _navigateTo,
        onOpenMenu: _openLeftSidebar,
      ),
      NotesScreen(store: widget.store),
      LibraryScreen(store: widget.store),
      ProfileScreen(
        store: widget.store,
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildLeftSidebar(context),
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
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
