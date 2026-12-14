import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/data.dart';

void main() {
  test('عدد المنتجات 34 (19 فلامنكو + 15 زيووو)', () {
    expect(products.length, 34);
    expect(products.where((p) => p.brandId == 'flamingo').length, 19);
    expect(products.where((p) => p.brandId == 'zeevo').length, 15);
  });

  test('مفيش أرقام منتجات مكررة', () {
    final ids = products.map((p) => p.id).toSet();
    expect(ids.length, products.length);
  });

  test('كل منتج ليه شركة وقسم موجودين', () {
    final brandIds = brands.map((b) => b.id).toSet();
    final catIds = categories.map((c) => c.id).toSet();
    for (final p in products) {
      expect(brandIds.contains(p.brandId), true, reason: p.id);
      expect(catIds.contains(p.categoryId), true, reason: p.id);
    }
  });

  test('سعر الكيس من الكرتونة', () {
    final f01 = products.firstWhere((p) => p.id == 'f01');
    expect(f01.bagPrice, closeTo(9.1, 0.001));
    final f14 = products.firstWhere((p) => p.id == 'f14');
    expect(f14.bagPrice, closeTo(13.65, 0.001));
  });
}