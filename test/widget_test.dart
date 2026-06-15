import 'package:flutter_test/flutter_test.dart';
import 'package:digital_clock/main.dart';

void main() {
  testWidgets('Digital clock smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const IClockApp());
    expect(find.byType(IClockApp), findsOneWidget);
  });
}
