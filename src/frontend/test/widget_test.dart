import 'package:flutter_test/flutter_test.dart';
import 'package:jasty/main.dart';

void main() {
  testWidgets('JastyApp builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const JastyApp());
    expect(find.byType(JastyApp), findsOneWidget);
  });
}