import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:student_management_app/main.dart';

void main() {
  testWidgets('Student manager starts on splash screen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const StudentManagementApp());

    expect(find.text('Student Manager'), findsOneWidget);
    expect(find.text('Week 2 Assignment'), findsOneWidget);
  });
}
