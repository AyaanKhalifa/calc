import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magic_calc/app.dart';

void main() {
  testWidgets('MagicCalcApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MagicCalcApp()),
    );
    // Verify the app renders successfully
    expect(find.text('Magic Calc'), findsWidgets);
  });
}
