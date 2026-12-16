import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../cart.dart';

/// التحقق من رقم موبايل مصري: 01xxxxxxxxx أو بصيغة دولية +20 / 20.
bool isValidEgyptianPhone(String input) {
  final digits = input.replaceAll(RegExp(r'[\s\-()]'), '');
  return RegExp(r'^(\+20|20|0)1[0125]\d{8}$').hasMatch(digits);
}

/// رقم مرجعي بسيط للطلب مبني على وقت إنشائه.
String orderReference(DateTime time) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'GD-${time.year}${two(time.month)}${two(time.day)}'
      '-${two(time.hour)}${two(time.minute)}${two(time.second)}';
}

/// نص الطلب الجاهز للنسخ والإرسال لتاجر الجملة.
String buildOrderText({
  required String reference,
  required DateTime createdAt,
  required String merchantName,
  required String shopName,
  required String phone,
  required String address,
  required String notes,
  required List<CartItem> items,
}) {
  final totalCartons = items.fold(0, (sum, item) => sum + item.quantity);
  final subtotal = items.fold(0.0, (sum, item) => sum + item.lineTotal);
  final retailValue = items.fold(0.0, (sum, item) => sum + item.retailValue);
  final margin = retailValue - subtotal;
  String two(int n) => n.toString().padLeft(2, '0');
  final date =
      '${createdAt.day}/${createdAt.month}/${createdAt.year} '
      '${two(createdAt.hour)}:${two(createdAt.minute)}';

  final lines = <String>[
    'طلب جديد - جملة الدولي',
    'رقم الطلب: $reference',
    'التاريخ: $date',
    '',
    'الاسم: $merchantName',
    if (shopName.isNotEmpty) 'المحل: $shopName',
    'الموبايل: $phone',
    'العنوان: $address',
    if (notes.isNotEmpty) 'ملاحظات: $notes',
    '',
    'الأصناف:',
    for (final item in items)
      '- ${item.product.name} × ${item.quantity} كرتونة '
          '(${formatMoney(item.product.packPrice)} للكرتونة) '
          '= ${formatMoney(item.lineTotal)}',
    '',
    'عدد الكراتين: $totalCartons',
    'إجمالي سعر الجملة: ${formatMoney(subtotal)}',
    'قيمة البيع للمستهلك: ${formatMoney(retailValue)}',
    'المكسب المتوقع: ${formatMoney(margin)}',
  ];
  return lines.join('\n');
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _shopController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _shopController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (cart.isEmpty) return;
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final reference = orderReference(now);
    final orderText = buildOrderText(
      reference: reference,
      createdAt: now,
      merchantName: _nameController.text.trim(),
      shopName: _shopController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      notes: _notesController.text.trim(),
      items: cart.items,
    );

    await Clipboard.setData(ClipboardData(text: orderText));
    cart.clear();
    if (!mounted) return;

    final navigator = Navigator.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تم تجهيز الطلب ✅'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('رقم الطلب: $reference'),
            const SizedBox(height: 8),
            const Text(
              'نص الطلب اتنسخ. الصقه وابعته لتاجر الجملة '
              'عشان يؤكد الطلب والتوصيل.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Clipboard.setData(ClipboardData(text: orderText)),
            child: const Text('انسخ الطلب تاني'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              navigator.popUntil((route) => route.isFirst);
            },
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إتمام الطلب',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          if (cart.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.black38,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'السلة فاضية، مفيش طلب يتمم.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('رجوع'),
                  ),
                ],
              ),
            );
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryCard(),
                const SizedBox(height: 20),
                const Text(
                  'بيانات التاجر',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'اسم التاجر *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'اكتب اسم التاجر'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _shopController,
                  decoration: const InputDecoration(
                    labelText: 'اسم المحل (اختياري)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'رقم الموبايل *',
                    hintText: '01xxxxxxxxx',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'اكتب رقم الموبايل';
                    }
                    if (!isValidEgyptianPhone(value)) {
                      return 'اكتب رقم موبايل مصري صحيح';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'المنطقة والعنوان *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'اكتب المنطقة والعنوان'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظات (اختياري)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.note_alt_outlined),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                const Text(
                  'لما تدوس تأكيد، هنجهز نص الطلب وننسخه عشان تبعته '
                  'لتاجر الجملة بنفسك. الطلب مش بيتبعت تلقائيًا لسه.',
                  style: TextStyle(color: Colors.black54, fontSize: 13),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'تأكيد ونسخ نص الطلب',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E8F3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ملخص الطلب',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (final item in cart.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.product.name} × ${item.quantity} كرتونة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Text(
                    formatMoney(item.lineTotal),
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          const Divider(height: 20),
          _row('عدد الكراتين', '${cart.totalCartons}'),
          _row('إجمالي سعر الجملة', formatMoney(cart.subtotal), bold: true),
          _row('قيمة البيع للمستهلك', formatMoney(cart.retailValue)),
          _row(
            'مكسبك المتوقع',
            formatMoney(cart.margin),
            bold: true,
            color: const Color(0xFF2E7D32),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false, Color? color}) {
    final style = TextStyle(
      fontSize: 14,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(value, style: style.copyWith(color: color)),
        ],
      ),
    );
  }
}
