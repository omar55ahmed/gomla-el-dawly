import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('يعرض التبويبات الأربعة', (WidgetTester tester) async {
    await tester.pumpWidget(const GomlaApp());

    expect(find.text('الأقسام'), findsWidgets);
    expect(find.text('العروض'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);
  });
}