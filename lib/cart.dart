import 'package:material_ui/material_ui.dart';
import 'models.dart';
import 'screens/cart_screen.dart';

/// تنسيق موحّد للأسعار في التطبيق كله.
String formatMoney(double value) => '${value.toStringAsFixed(2)} ج.م';

/// حسابات سعر الكرتونة من بيانات المنتج الموجودة أصلًا.
extension ProductPricing on Product {
  /// قيمة بيع أكياس الكرتونة للمستهلك.
  double get cartonRetailValue => retailBagPrice * packQty;

  /// مكسب التاجر المتوقع من الكرتونة الواحدة.
  double get cartonMargin => cartonRetailValue - packPrice;
}

/// صنف واحد في السلة: منتج وعدد الكراتين المطلوبة منه.
class CartItem {
  final Product product;
  final int quantity; // عدد الكراتين

  const CartItem({required this.product, required this.quantity});

  double get lineTotal => product.packPrice * quantity;
  double get retailValue => product.cartonRetailValue * quantity;
  double get margin => product.cartonMargin * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(product: product, quantity: quantity ?? this.quantity);
  }
}

/// سلة الطلب. الكميات دايمًا بعدد الكراتين، مش الأكياس.
class Cart extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  int quantityOf(Product product) => _items[product.id]?.quantity ?? 0;

  int get totalCartons =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  /// إجمالي سعر الجملة اللي التاجر هيدفعه.
  double get subtotal =>
      _items.values.fold(0.0, (sum, item) => sum + item.lineTotal);

  /// قيمة بيع البضاعة للمستهلك بالسعر المعلن.
  double get retailValue =>
      _items.values.fold(0.0, (sum, item) => sum + item.retailValue);

  /// المكسب المتوقع للتاجر = قيمة البيع - سعر الجملة.
  double get margin => retailValue - subtotal;

  void add(Product product, [int quantity = 1]) {
    if (quantity <= 0) return;
    setQuantity(product, quantityOf(product) + quantity);
  }

  void setQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      remove(product);
      return;
    }
    _items[product.id] = CartItem(product: product, quantity: quantity);
    notifyListeners();
  }

  void remove(Product product) {
    if (_items.remove(product.id) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}

/// السلة المشتركة للتطبيق كله.
final cart = Cart();

/// زرار إضافة / عدّاد كمية بيعكس حالة السلة لمنتج معين.
/// بيظهر زرار + لو المنتج مش في السلة، و(- كمية +) لو موجود.
class CartQuantityControls extends StatelessWidget {
  final Product product;

  const CartQuantityControls({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final quantity = cart.quantityOf(product);
        if (quantity == 0) {
          return IconButton.filled(
            onPressed: () => cart.add(product),
            icon: const Icon(Icons.add),
            tooltip: 'ضيف للسلة',
          );
        }
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE4EDF9),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFF0A5CB8), width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => cart.setQuantity(product, quantity - 1),
                icon: const Icon(Icons.remove),
                tooltip: 'قلل كرتونة',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
              Text(
                '$quantity',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => cart.add(product),
                icon: const Icon(Icons.add),
                tooltip: 'زوّد كرتونة',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// زرار السلة العائم، عليه عدد الكراتين وبيفتح شاشة السلة.
class CartFab extends StatelessWidget {
  const CartFab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final count = cart.totalCartons;
        return FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
          tooltip: 'سلة الطلب',
          child: Badge(
            label: Text('$count'),
            isLabelVisible: count > 0,
            child: const Icon(Icons.shopping_cart),
          ),
        );
      },
    );
  }
}
