import 'package:flutter_test/flutter_test.dart';
import 'package:cognistudy_ai/main.dart';

void main() {
  testWidgets(
    'CogniStudyApp renders 4-tab mobile navigation and opens Pages Gallery',
    (WidgetTester tester) async {
      await tester.pumpWidget(const CogniStudyApp());
      expect(find.text('CogniStudy'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('Library'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      await tester.tap(find.text('Pages'));
      await tester.pumpAndSettle();
      expect(find.text('Pages Gallery'), findsOneWidget);
    },
  );
}
