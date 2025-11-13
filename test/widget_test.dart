import 'package:flutter_test/flutter_test.dart';
import 'package:anime_app/main.dart';

void main() {
  testWidgets('App runs smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());
    expect(find.byType(MyApp), findsOneWidget);
  });
}
