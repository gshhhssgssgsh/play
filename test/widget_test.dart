import 'package:flutter_test/flutter_test.dart';
import 'package:dream_jewel/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const DreamJewelApp());
    expect(find.byType(DreamJewelApp), findsOneWidget);
  });
}
