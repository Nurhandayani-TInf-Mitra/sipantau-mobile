import 'package:flutter_test/flutter_test.dart';
import 'package:sipantau_mobile/main.dart';

void main() {
  testWidgets('SiPantauApp berhasil dibangun', (WidgetTester tester) async {
    await tester.pumpWidget(const SiPantauApp());

    expect(find.byType(SiPantauApp), findsOneWidget);
  });
}
