import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('تبويب الأقسام يعرض الأقسام', (WidgetTester tester) async {
    await tester.pumpWidget(const GomlaApp());

    await tester.tap(find.text('الأقسام'));
    await tester.pumpAndSettle();

    expect(find.text('شيبسي ومقرمشات'), findsOneWidget);
    expect(find.text('المنظفات'), findsOneWidget);
  });
}