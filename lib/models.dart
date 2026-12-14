class Category {
  final String id;
  final String name;
  final String emoji;
  const Category(this.id, this.name, this.emoji);
}

class Brand {
  final String id;
  final String name;
  final String categoryId;
  const Brand(this.id, this.name, this.categoryId);
}

class Product {
  final String id;
  final String brandId;
  final String categoryId;
  final String name;
  final int packQty; // عدد الأكياس في الكرتونة
  final double packPrice; // سعر الكرتونة
  final double retailBagPrice; // سعر بيع الكيس للمستهلك
  final String image; // مسار الصورة (هنضيف الصور في خطوة لاحقة)

  const Product({
    required this.id,
    required this.brandId,
    required this.categoryId,
    required this.name,
    required this.packQty,
    required this.packPrice,
    required this.retailBagPrice,
    required this.image,
  });

  // سعر الكيس الواحد من الكرتونة
  double get bagPrice => packPrice / packQty;
}