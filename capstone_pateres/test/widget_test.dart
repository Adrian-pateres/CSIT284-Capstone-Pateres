import 'package:flutter_test/flutter_test.dart';
import 'package:capstone_pateres/main.dart';

void main() {
  testWidgets('BookTrackerApp renders app bar title', (WidgetTester tester) async {
    await tester.pumpWidget(const BookTrackerApp());
    expect(find.text('Book Borrowing Tracker'), findsOneWidget);
  });
}