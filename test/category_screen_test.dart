import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/cart.dart';
import 'package:flutter_application_1/main.dart';

Future<void> openChips(WidgetTester tester) async {
  await tester.pumpWidget(const GomlaApp());
  await tester.tap(find.text('الأقسام'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('شيبسي ومقرمشات'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('صفحة القسم تعرض الشركات والمنتجات', (tester) async {
    await openChips(tester);

    expect(find.text('كل الشركات'), findsOneWidget);
    expect(find.text('فلامنكو ذرة بطعم الجبنة المتبلة'), findsOneWidget);
  });

  testWidgets('اختيار شركة يفلتر المنتجات', (tester) async {
    await openChips(tester);

    await tester.tap(find.text('زيووو').first);
    await tester.pumpAndSettle();

    expect(find.text('فلامنكو ذرة بطعم الجبنة المتبلة'), findsNothing);
    expect(find.text('زيووو أراميش بافس بطعم الطماطم'), findsOneWidget);
  });

  testWidgets('زرار + يزوّد عدّاد السلة', (tester) async {
    cartCount.value = 0;
    await openChips(tester);

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();

    expect(cartCount.value, 1);
  });
}