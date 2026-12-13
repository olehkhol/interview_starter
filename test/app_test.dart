import 'package:flutter_test/flutter_test.dart';
import 'package:interview_starter/app.dart';

void main() {
  testWidgets('app opens the home page', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
  });
}
