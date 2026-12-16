import 'package:flutter_test/flutter_test.dart';
import 'package:cognistudy_ai/main.dart';
import 'package:cognistudy_ai/services/api_service.dart';

void main() {
  testWidgets('AuthScreen allows Continue as Guest into 4-tab MainShell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CogniStudyApp(skipSplash: true));
    expect(find.text('Welcome to CogniStudy'), findsOneWidget);
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('CogniStudy'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('CogniStudyApp opens Pages Gallery with 16 pages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const CogniStudyApp(startAuthenticated: true, skipSplash: true),
    );
    await tester.tap(find.text('Pages'));
    await tester.pumpAndSettle();
    expect(find.text('Pages Gallery'), findsOneWidget);
    expect(find.text('16 Pages'), findsOneWidget);
  });

  testWidgets('Notes tab generates Cornell summary via local fallback', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const CogniStudyApp(startAuthenticated: true, skipSplash: true),
    );
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Biology'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cornell'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate Notes'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cornell Study Notes'), findsOneWidget);
  });

  test('StudyApiService falls back to Smart Local Engine when offline', () async {
    final api = StudyApiService(backendUrl: 'http://127.0.0.1:59999');
    final summary = await api.summarizeNotes(
      text:
          'Cellular respiration converts glucose into ATP inside mitochondria.',
      focus: 'qa',
      includeQuestions: true,
    );
    expect(api.lastEngineUsed, 'Smart Local Engine');
    expect(summary, contains('Q&A Study Guide'));
    expect(summary, contains('Self-Check Practice Questions'));
  });
}
