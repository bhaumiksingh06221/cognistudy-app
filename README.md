# CogniStudy App (Flutter & Dart)

Clean, user-friendly mobile application UI for **CogniStudy AI**, built in phases following a mobile-balanced Material 3 architecture.

## Phase 1: Mobile Foundation & Core Navigation
- **Memomoo-inspired minimal theme** (`lib/theme/app_theme.dart`) with light-first airy surfaces + dark mode toggle.
- **4-state fallback widget** (`lib/widgets/async_state_view.dart`) for Loading, Error, Empty, and Success states so no screen renders blank.
- **4-tab bottom navigation** (`lib/main.dart`): Home, Notes, Library, and Profile + modal AI Assistant sheet and Android Pages Gallery.
