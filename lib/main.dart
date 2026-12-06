import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const YoussefElarishyPosApp());
}

class YoussefElarishyPosApp extends StatelessWidget {
  const YoussefElarishyPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'يوسف العريشي للتجارة ومواد البناء',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A5F)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class PosItem {
  final String name;
  final String unit;
  final double price;
  int quantity;

  PosItem({
    required this.name,
    required this.unit,
    required this.price,
    this.quantity = 0,
  });

  double get subtotal => price * quantity;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<PosItem> _items = [
    PosItem(name: 'أسمنت بورتلاندي عادي', unit: 'شكارة', price: 185.0),
    PosItem(name: 'حديد تسليح 12 مم', unit: 'طن', price: 38500.0),
    PosItem(name: 'رمل ناعم مغسول', unit: 'متر مكعب', price: 140.0),
    PosItem(name: 'طوب أحمر طفلي', unit: 'ألف طوبة', price: 1650.0),
    PosItem(name: 'جبس أبيض مصيص', unit: 'شكارة', price: 95.0),
    PosItem(name: 'سن مقاس 1', unit: 'متر مكعب', price: 290.0),
  ];

  double get _totalAmount =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);

  int get _selectedCount =>
      _items.where((item) => item.quantity > 0).length;

  void _changeQty(int index, int delta) {
    setState(() {
      final next = _items[index].quantity + delta;
      if (next >= 0) {
        _items[index].quantity = next;
      }
    });
  }

  void _clearInvoice() {
    setState(() {
      for (final item in _items) {
        item.quantity = 0;
      }
    });
  }

  void _completeOrder() {
    if (_totalAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر صنفاً واحداً على الأقل لإصدار الفاتورة')),
      );
      return;
    }

    final total = _totalAmount.toStringAsFixed(2);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد فاتورة البيع'),
        content: Text(
          'إجمالي الفاتورة: $total ج.م\nعدد الأصناف المختارة: $_selectedCount',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _clearInvoice();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تسجيل الفاتورة بنجاح')),
              );
            },
            child: const Text('تأكيد وحفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('يوسف العريشي للتجارة ومواد البناء'),
          actions: [
            IconButton(
              onPressed: _clearInvoice,
              tooltip: 'تفريغ الفاتورة',
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: _items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Card(
                    child: ListTile(
                      title: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'السعر: ${item.price.toStringAsFixed(2)} ج.م / ${item.unit}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _changeQty(index, -1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _changeQty(index, 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('الإجمالي المستحق'),
                        Text(
                          '${_totalAmount.toStringAsFixed(2)} ج.م',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: _completeOrder,
                      icon: const Icon(Icons.receipt_long),
                      label: const Text('إصدار فاتورة'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
