import 'package:material_ui/material_ui.dart';

/// عدد الأصناف في السلة (مؤقت: هيتحول لسلة حقيقية بعدين)
final ValueNotifier<int> cartCount = ValueNotifier<int>(0);

class CartFab extends StatelessWidget {
  const CartFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شاشة السلة هنعملها في خطوة جاية')),
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: cartCount,
        builder: (context, n, _) => Badge(
          label: Text('$n'),
          isLabelVisible: n > 0,
          child: const Icon(Icons.shopping_cart),
        ),
      ),
    );
  }
}
