import 'package:flutter/material.dart';
import 'inventory_screen.dart';
import 'pdf_importer_screen.dart';
import 'pos_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('يوسف العريشي للتجارة ومواد البناء'),
        centerTitle: true,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              elevation: 2,
              child: Column(
                children: [
                  SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/youssef_banner.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: colorScheme.primaryContainer,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.construction,
                          size: 64,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Text(
                          'يوسف العريشي للتجارة ومواد البناء',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'نظام الكاشير والمخازن وإدارة الفواتير — يعمل أوفلاين',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildMenuCard(
              context: context,
              title: 'شاشة الكاشير (POS)',
              subtitle: 'إصدار فواتير البيع وطباعة حرارية أو A4',
              icon: Icons.point_of_sale,
              color: Colors.teal.shade700,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PosScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              context: context,
              title: 'إدارة المخزن والأصناف',
              subtitle: 'الأقسام، الأسعار، الكميات، وتنبيهات النواقص',
              icon: Icons.inventory_2,
              color: const Color(0xFF1E3A5F),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InventoryScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              context: context,
              title: 'استيراد الفواتير (PDF / تصوير OCR)',
              subtitle: 'قراءة الفواتير وتسكين الأصناف في المخزن',
              icon: Icons.document_scanner,
              color: Colors.deepOrange.shade700,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PdfImporterScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1.5,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
