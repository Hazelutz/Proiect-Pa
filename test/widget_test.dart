import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FacultyEventsApp());
    expect(find.text('Evenimente Facultate'), findsOneWidget);
  });
}