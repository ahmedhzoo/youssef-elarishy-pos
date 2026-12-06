import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List> _categories = [];
  List> _products = [];
  String _selectedCategory = 'الكل';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final cats = await DbHelper.instance.getCategories();
    final prods = await DbHelper.instance.getProducts(
      category: _selectedCategory == 'الكل' ? null : _selectedCategory,
    );
    if (!mounted) return;
    setState(() {
      _categories = cats;
      _products = prods;
      _isLoading = false;
    });
  }

  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة قسم جديد'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'اسم القسم (مثال: سيراميك، عوازل)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );

    if (result == true && controller.text.trim().isNotEmpty) {
      await DbHelper.instance.addCategory(controller.text.trim());
      await _loadData();
    }
  }

  Future<void> _showProductForm({Map<String, dynamic>? existing}) async {
    final nameCtrl = TextEditingController(text: existing?['name']?.toString() ?? '');
    final barcodeCtrl =
        TextEditingController(text: existing?['barcode']?.toString() ?? '');
    final unitCtrl =
        TextEditingController(text: existing?['unit']?.toString() ?? 'شيكارة');
    final costCtrl = TextEditingController(
      text: existing != null ? ((existing['cost_price'] ?? 0) as num).toString() : '0',
    );
    final saleCtrl = TextEditingController(
      text: existing != null ? ((existing['sale_price'] ?? 0) as num).toString() : '0',
    );
    final stockCtrl = TextEditingController(
      text: existing != null ? ((existing['stock_qty'] ?? 0) as num).toString() : '0',
    );
    final minStockCtrl = TextEditingController(
      text: existing != null ? ((existing['min_stock'] ?? 5) as num).toString() : '5',
    );

    String chosenCategory = existing?['category_name']?.toString() ??
        (_categories.isNotEmpty ? _categories.first['name'].toString() : 'عام');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'إضافة صنف جديد' : 'تعديل صنف'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم الصنف *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: chosenCategory,
                  decoration: const InputDecoration(
                    labelText: 'القسم',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    ..._categories.map(
                      (c) => DropdownMenuItem(
                        value: c['name'].toString(),
                        child: Text(c['name'].toString()),
                      ),
                    ),
                    if (!_categories.any((c) => c['name'].toString() == chosenCategory))
                      DropdownMenuItem(
                        value: chosenCategory,
                        child: Text(chosenCategory),
                      ),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => chosenCategory = val);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: unitCtrl,
                  decoration: const InputDecoration(
                    labelText: 'الوحدة (شيكارة، طن، لفة، متر...)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: barcodeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'الباركود (اختياري)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: costCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'سعر الشراء',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: saleCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'سعر البيع',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'الكمية بالمخزن',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: minStockCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'حد التنبيه',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      final data = {
        'name': nameCtrl.text.trim(),
        'barcode': barcodeCtrl.text.trim().isEmpty ? null : barcodeCtrl.text.trim(),
        'category_name': chosenCategory,
        'unit': unitCtrl.text.trim().isEmpty ? 'وحدة' : unitCtrl.text.trim(),
        'cost_price': double.tryParse(costCtrl.text.trim()) ?? 0.0,
        'sale_price': double.tryParse(saleCtrl.text.trim()) ?? 0.0,
        'stock_qty': double.tryParse(stockCtrl.text.trim()) ?? 0.0,
        'min_stock': double.tryParse(minStockCtrl.text.trim()) ?? 5.0,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (existing == null) {
        await DbHelper.instance.insertProduct(data);
      } else {
        await DbHelper.instance.updateProduct(existing['id'] as int, data);
      }
      await _loadData();
    }
  }

  Future<void> _deleteProduct(int id) async {
    await DbHelper.instance.deleteProduct(id);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final filterOptions = ['الكل', ..._categories.map((c) => c['name'].toString())];

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة المخزن والأصناف'),
        actions: [
          IconButton(
            onPressed: _showAddCategoryDialog,
            icon: const Icon(Icons.create_new_folder),
            tooltip: 'إضافة قسم',
          ),
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductForm(),
        icon: const Icon(Icons.add),
        label: const Text('إضافة صنف'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    scrollDirection: Axis.horizontal,
                    itemCount: filterOptions.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = filterOptions[index];
                      final selected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) async {
                          setState(() => _selectedCategory = cat);
                          await _loadData();
                        },
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _products.isEmpty
                      ? const Center(
                          child: Text('لا توجد أصناف مسجلة بعد — اضغط «إضافة صنف»'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(10, 4, 10, 80),
                          itemCount: _products.length,
                          itemBuilder: (context, index) {
                            final p = _products[index];
                            final stock = ((p['stock_qty'] ?? 0) as num).toDouble();
                            final minStock = ((p['min_stock'] ?? 5) as num).toDouble();
                            final salePrice = ((p['sale_price'] ?? 0) as num).toDouble();
                            final isLow = stock <= minStock;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        p['name'].toString(),
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    if (isLow)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade100,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'نواقص',
                                          style: TextStyle(
                                            color: Colors.red.shade900,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                subtitle: Text(
                                  'القسم: ${p['category_name']} | الرصيد: $stock ${p['unit']} | البيع: ${salePrice.toStringAsFixed(2)} ج.م',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blueGrey),
                                      onPressed: () => _showProductForm(existing: p),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                                      onPressed: () => _deleteProduct(p['id'] as int),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
