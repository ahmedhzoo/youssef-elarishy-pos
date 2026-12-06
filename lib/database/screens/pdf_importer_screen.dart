import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import '../database/db_helper.dart';

class PdfImporterScreen extends StatefulWidget {
  const PdfImporterScreen({super.key});

  @override
  State<PdfImporterScreen> createState() => _PdfImporterScreenState();
}

class _PdfImporterScreenState extends State<PdfImporterScreen> {
  final TextEditingController _rawTextController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  final List> _parsedRows = [];
  bool _isScanning = false;
  bool _isApplying = false;

  @override
  void dispose() {
    _rawTextController.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _scanImage(ImageSource source) async {
    setState(() => _isScanning = true);
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (file == null) return;

      final inputImage = InputImage.fromFilePath(file.path);
      final recognized = await _textRecognizer.processImage(inputImage);

      if (!mounted) return;
      setState(() {
        _rawTextController.text = recognized.text;
      });
      _parseLinesFromText();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر قراءة الصورة: $e')),
      );
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  void _parseLinesFromText() {
    final lines = _rawTextController.text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final parsed = >[];
    final numberRegex = RegExp(r'(\d+(?:\.\d+)?)');

    for (final line in lines) {
      final matches = numberRegex.allMatches(line).toList();
      double qty = 1.0;
      double unitPrice = 0.0;
      String name = line;

      if (matches.isNotEmpty) {
        qty = double.tryParse(matches.first.group(1)!) ?? 1.0;
        if (matches.length >= 2) {
          unitPrice = double.tryParse(matches[1].group(1)!) ?? 0.0;
        }
        name = line.replaceAll(numberRegex, '').replaceAll(RegExp(r'[-–:|]+'), ' ').trim();
      }

      if (name.isEmpty) name = line;

      parsed.add({
        'name': name,
        'qty': qty,
        'unit_price': unitPrice,
        'unit': 'وحدة',
        'category_name': 'أدوات ومهمات',
      });
    }

    setState(() {
      _parsedRows
        ..clear()
        ..addAll(parsed);
    });
  }

  Future<void> _applyToInventory() async {
    if (_parsedRows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد بنود مستخرجة لتسكينها في المخزن')),
      );
      return;
    }

    setState(() => _isApplying = true);
    try {
      final existingProducts = await DbHelper.instance.getProducts();
      final now = DateTime.now().toIso8601String();

      for (final row in _parsedRows) {
        final rowName = row['name'].toString().trim();
        final addedQty = ((row['qty'] ?? 0) as num).toDouble();
        final unitPrice = ((row['unit_price'] ?? 0) as num).toDouble();

        if (rowName.isEmpty || addedQty <= 0) continue;

        Map<String, dynamic>? matched;
        for (final p in existingProducts) {
          if (p['name'].toString().trim().toLowerCase() == rowName.toLowerCase()) {
            matched = p;
            break;
          }
        }

        if (matched != null) {
          final currentStock = ((matched['stock_qty'] ?? 0) as num).toDouble();
          await DbHelper.instance.updateProduct(matched['id'] as int, {
            'stock_qty': currentStock + addedQty,
            'cost_price': unitPrice > 0 ? unitPrice : matched['cost_price'],
            'updated_at': now,
          });
        } else {
          await DbHelper.instance.insertProduct({
            'name': rowName,
            'barcode': null,
            'category_name': row['category_name'] ?? 'أدوات ومهمات',
            'unit': row['unit'] ?? 'وحدة',
            'cost_price': unitPrice,
            'sale_price': unitPrice > 0 ? unitPrice * 1.15 : 0.0,
            'stock_qty': addedQty,
            'min_stock': 5.0,
            'updated_at': now,
          });
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تسكين البنود وتحديث المخزن بنجاح')),
      );
    } finally {
      if (mounted) setState(() => _isApplying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استيراد الفواتير (PDF / OCR)'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isScanning ? null : () => _scanImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('تصوير فاتورة'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isScanning ? null : () => _scanImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('اختيار صورة'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rawTextController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'النص المستخرج أو سطور الفاتورة (مثال: أسمنت 50 180)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _parseLinesFromText,
              icon: const Icon(Icons.auto_fix_high),
              label: const Text('تحليل السطور إلى أصناف'),
            ),
            const SizedBox(height: 14),
            if (_parsedRows.isNotEmpty) ...[
              const Text(
                'البنود الجاهزة للتسكين في المخزن:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              ..._parsedRows.asMap().entries.map((entry) {
                final idx = entry.key;
                final r = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    title: Text(r['name'].toString()),
                    subtitle: Text(
                      'الكمية: ${r['qty']} | السعر: ${r['unit_price']} | القسم: ${r['category_name']}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => setState(() => _parsedRows.removeAt(idx)),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 10),
              _isApplying
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _applyToInventory,
                      icon: const Icon(Icons.save_alt),
                      label: const Text('تسكين الفاتورة في المخزن'),
                    ),
            ],
          ],
        ),
      ),
    );
  }
}
