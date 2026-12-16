import 'package:material_ui/material_ui.dart';
import '../cart.dart';
import '../data.dart';
import '../models.dart';

const _blue = Color(0xFF0A5CB8);

const _brandColors = <String, Color>{
  'zeevo': Color(0xFFE8531F),
  'flamingo': Color(0xFF2E9D4A),
  'chicka': Color(0xFFC62828),
  'break': Color(0xFF6A3FB5),
  'windows': Color(0xFF1565C0),
  'chillout': Color(0xFF00897B),
  'cornice': Color(0xFFE0A100),
  'roo': Color(0xFFAD1457),
  'lion': Color(0xFFEF6C00),
  'crunchy': Color(0xFF283593),
  'cheetos': Color(0xFFFF8F00),
  'ringo': Color(0xFF6D4C41),
  'chipsy': Color(0xFFD32F2F),
};

class CategoryScreen extends StatefulWidget {
  final Category category;

  const CategoryScreen({super.key, required this.category});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String? _brandId; // null = كل الشركات

  @override
  Widget build(BuildContext context) {
    final catBrands =
        brands.where((b) => b.categoryId == widget.category.id).toList();
    final list = products
        .where((p) =>
            p.categoryId == widget.category.id &&
            (_brandId == null || p.brandId == _brandId))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      floatingActionButton: const CartFab(),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(14, 14, 14, 8),
              child: Text(
                'الشركات',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 108,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  _BrandChip(
                    label: 'كل الشركات',
                    inner: 'الكل',
                    color: _blue,
                    selected: _brandId == null,
                    onTap: () => setState(() => _brandId = null),
                  ),
                  for (final b in catBrands)
                    _BrandChip(
                      label: b.name,
                      inner: b.name,
                      color: _brandColors[b.id] ?? _blue,
                      selected: _brandId == b.id,
                      onTap: () => setState(() => _brandId = b.id),
                    ),
                ],
              ),
            ),
          ),
          if (list.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text('لسه مفيش منتجات للشركة دي. التاجر هيضيفها قريبًا.'),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 90),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _ProductCard(product: list[i]),
                childCount: list.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.52,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandChip extends StatelessWidget {
  final String label;
  final String inner;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _BrandChip({
    required this.label,
    required this.inner,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 82,
        child: Column(
          children: [
            Container(
              width: 66,
              height: 66,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? const Color(0xFF0D2146) : Colors.transparent,
                  width: 3,
                ),
              ),
              child: Text(
                inner,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final p = product;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E8F3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    p.image,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) => const Center(
                      child: Text('🍟', style: TextStyle(fontSize: 48)),
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: 0,
                  start: 0,
                  child: CartQuantityControls(product: p),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${p.packPrice.toStringAsFixed(2)} ج.م',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            '${p.packQty} كيس - ${p.bagPrice.toStringAsFixed(2)} ج.م للكيس',
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
          Text(
            'تكسب ${formatMoney(p.cartonMargin)} في الكرتونة',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            p.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
