import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/cart.dart';
import 'package:flutter_application_1/models.dart';
import 'package:flutter_application_1/screens/checkout_screen.dart';

Product makeProduct({
  String id = 'p1',
  double packPrice = 91,
  double retailBagPrice = 10,
}) {
  return Product(
    id: id,
    brandId: 'flamingo',
    categoryId: 'chips',
    name: 'منتج $id',
    packQty: 10,
    packPrice: packPrice,
    retailBagPrice: retailBagPrice,
    image: 'assets/products/$id.jpg',
  );
}

void main() {
  group('السلة', () {
    test('تبدأ فاضية', () {
      final c = Cart();
      expect(c.isEmpty, true);
      expect(c.totalCartons, 0);
      expect(c.subtotal, 0);
      expect(c.margin, 0);
    });

    test('الإضافة بتزوّد الكمية لنفس المنتج', () {
      final c = Cart();
      final p = makeProduct();
      c.add(p);
      c.add(p);
      c.add(p, 3);
      expect(c.items.length, 1);
      expect(c.quantityOf(p), 5);
      expect(c.totalCartons, 5);
    });

    test('setQuantity بصفر أو أقل بيشيل الصنف', () {
      final c = Cart();
      final p = makeProduct();
      c.add(p, 2);
      c.setQuantity(p, 0);
      expect(c.isEmpty, true);
      c.add(p);
      c.setQuantity(p, -1);
      expect(c.isEmpty, true);
    });

    test('remove وclear', () {
      final c = Cart();
      final a = makeProduct(id: 'a');
      final b = makeProduct(id: 'b');
      c.add(a);
      c.add(b, 2);
      c.remove(a);
      expect(c.items.length, 1);
      expect(c.quantityOf(b), 2);
      c.clear();
      expect(c.isEmpty, true);
      expect(c.totalCartons, 0);
    });

    test('الإجمالي والمكسب من سعر الكرتونة وسعر البيع', () {
      final c = Cart();
      // كرتونة بـ91، بيعها 10 أكياس × 10 = 100، المكسب 9.
      c.add(makeProduct(), 2);
      // كريسبس بـ136.5، بيعها 10 × 15 = 150، المكسب 13.5.
      c.add(
        makeProduct(id: 'crisps', packPrice: 136.5, retailBagPrice: 15),
      );
      expect(c.totalCartons, 3);
      expect(c.subtotal, closeTo(318.5, 0.001));
      expect(c.retailValue, closeTo(350, 0.001));
      expect(c.margin, closeTo(31.5, 0.001));
    });

    test('مكسب الكرتونة الواحدة', () {
      expect(makeProduct().cartonMargin, closeTo(9, 0.001));
      expect(
        makeProduct(packPrice: 136.5, retailBagPrice: 15).cartonMargin,
        closeTo(13.5, 0.001),
      );
    });
  });

  group('إتمام الطلب', () {
    test('التحقق من رقم الموبايل المصري', () {
      expect(isValidEgyptianPhone('01012345678'), true);
      expect(isValidEgyptianPhone('01112345678'), true);
      expect(isValidEgyptianPhone('01212345678'), true);
      expect(isValidEgyptianPhone('01512345678'), true);
      expect(isValidEgyptianPhone('+201012345678'), true);
      expect(isValidEgyptianPhone('010 1234 5678'), true);
      expect(isValidEgyptianPhone('01312345678'), false);
      expect(isValidEgyptianPhone('0101234567'), false);
      expect(isValidEgyptianPhone(''), false);
      expect(isValidEgyptianPhone('abc'), false);
    });

    test('نص الطلب فيه الأصناف والإجماليات وبيانات التاجر', () {
      final c = Cart();
      c.add(makeProduct(), 2);
      final text = buildOrderText(
        reference: 'GD-20261216-120000',
        createdAt: DateTime(2026, 12, 16, 12),
        merchantName: 'عمر',
        shopName: 'محل النور',
        phone: '01012345678',
        address: 'الجيزة',
        notes: '',
        items: c.items,
      );
      expect(text, contains('رقم الطلب: GD-20261216-120000'));
      expect(text, contains('الاسم: عمر'));
      expect(text, contains('المحل: محل النور'));
      expect(text, contains('× 2 كرتونة'));
      expect(text, contains('عدد الكراتين: 2'));
      expect(text, contains('إجمالي سعر الجملة: 182.00 ج.م'));
      expect(text, contains('المكسب المتوقع: 18.00 ج.م'));
      expect(text, isNot(contains('ملاحظات:')));
    });
  });
}
