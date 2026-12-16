import 'package:flutter_test/flutter_test.dart';
import 'package:cognistudy_ai/main.dart';

void main() {
  testWidgets('CogniStudyApp renders Dashboard and Gallery tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CogniStudyApp());
    expect(find.text('CogniStudy AI'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });
}
