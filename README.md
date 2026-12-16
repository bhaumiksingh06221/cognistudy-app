# CogniStudy App (Flutter & Dart)

Clean, user-friendly Android mobile application UI for **CogniStudy AI**, inspired by minimal AI note-taker & project library design and built in 4 phases.

## Phases Implemented
- **Phase 1 — Foundation**: Light-first Memomoo-inspired Material 3 theme + Dark Mode (`lib/theme/app_theme.dart`), 4-state `AsyncStateView` (`lib/widgets/async_state_view.dart`), and uncluttered 4-tab `NavigationBar` (`lib/main.dart`).
- **Phase 2 — Core Screens**: Compact Home/Dashboard (`dashboard_screen.dart`), AI Notes with bottom-sheet options (`notes_screen.dart`), and Project Library with tap-to-preview bottom sheet (`library_screen.dart`).
- **Phase 3 — Secondary Screens**: Mobile-balanced Flashcards (`flashcards_screen.dart`), AI Quiz (`quiz_screen.dart`), Study Planner & Pomodoro Timer (`planner_screen.dart`), Analytics (`analytics_screen.dart`), and responsive Pages Gallery (`gallery_screen.dart`).
- **Phase 4 — Polish & Launch Readiness**: Mind Map expand/collapse (`mindmap_screen.dart`), Profile URL/API validation (`profile_screen.dart`), AI Tutor quick prompts (`ai_assistant_sheet.dart`), and widget tests (`test/widget_test.dart`).

## Running on Android (Requires Flutter SDK)
```powershell
flutter create . --platforms=android
flutter pub get
flutter test
flutter run
```
