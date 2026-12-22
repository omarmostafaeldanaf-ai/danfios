import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../models/hadith_models.dart';
import '../state/app_controller.dart';

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  String _selectedCategory = 'الكل';

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final list = _selectedCategory == 'الكل'
        ? curatedHadiths
        : curatedHadiths.where((h) => h.categoryAr == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(title: const Text('الحديث الشريف')),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: hadithCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final cat = hadithCategories[idx];
                return ChoiceChip(
                  label: Text(cat),
                  selected: _selectedCategory == cat,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              itemCount: list.length,
              itemBuilder: (_, idx) {
                final h = list[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          h.collectionAr,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          h.textAr,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 20,
                            height: 1.85,
                            color: p.onBackground,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                h.sourceAr,
                                style: TextStyle(
                                    fontSize: 12, color: p.onSurfaceVariant),
                              ),
                            ),
                            IconButton(
                              tooltip: 'نسخ',
                              icon: const Icon(Icons.copy_rounded, size: 19),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(
                                      text: '${h.textAr}\n[${h.sourceAr}]'),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('تم نسخ الحديث')),
                                );
                              },
                            ),
                            IconButton(
                              tooltip: 'مشاركة',
                              icon: const Icon(Icons.share_rounded, size: 19),
                              onPressed: () => Share.share(
                                '${h.textAr}\n\n[${h.sourceAr}] — تطبيق الدنف',
                              ),
                            ),
                          ],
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
