import 'package:flutter_test/flutter_test.dart';

import 'package:hirepath_test/main.dart';
import 'package:hirepath_test/navigation/app_nav.dart';

void main() {
  testWidgets('App starts on the role selection gate', (WidgetTester tester) async {
    await tester.pumpWidget(const HirePathApp());

    expect(find.byType(WelcomeGate), findsOneWidget);
  });
}
