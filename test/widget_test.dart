import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/main.dart';

void main() {
  testWidgets('component preview renders', (tester) async {
    await tester.pumpWidget(const PreviewApp());
    expect(find.text('Component preview'), findsOneWidget);
  });
}