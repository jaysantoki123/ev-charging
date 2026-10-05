import 'package:flutter_test/flutter_test.dart';
import 'package:ev_charging/main.dart';

void main() {
  testWidgets('VoltNetwork Login screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KineticEvApp());
    expect(find.text('VoltNetwork'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
  });
}
