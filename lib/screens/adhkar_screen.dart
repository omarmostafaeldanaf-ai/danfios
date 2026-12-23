import 'package:flutter/material.dart';
import '../models/adhkar_models.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/realistic_sabha_view.dart';
import 'dhikr_reminder_screen.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({
    super.key,
    required this.controller,
    this.initialCategory,
  });

  final AppController controller;
  final AdhkarCategory? initialCategory;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  int _tab = 0; // 0 = Adhkar, 1 = Sabha
  late AdhkarCategory _category;
  String _search = '';
  double _fontSize = 18;
  final Map<String, int> _progress = {};

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory ?? AdhkarCategory.morning;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.palette;
        final items = adhkarCatalog.where((item) {
          if (_search.trim().isNotEmpty) {
            final q = normalizeArabicForSearch(_search.trim());
            return normalizeArabicForSearch('${item.titleAr} ${item.textAr}')
                .contains(q);
          }
          return item.category == _category;
        }).toList();

        return Scaffold(
          backgroundColor: p.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'الأذكار والمسبحة',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: p.onBackground,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(
                          () => _fontSize = (_fontSize - 2).clamp(14, 28)),
                      icon: const Icon(Icons.text_decrease_rounded),
                    ),
                    IconButton(
                      onPressed: () => setState(
                          () => _fontSize = (_fontSize + 2).clamp(14, 28)),
                      icon: const Icon(Icons.text_increase_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('الأذكار اليومية')),
                    ButtonSegment(value: 1, label: Text('المسبحة الإلكترونية')),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (s) => setState(() => _tab = s.first),
                ),
                const SizedBox(height: 12),
                _buildReminderBanner(context, c, p),
                const SizedBox(height: 12),
                if (_tab == 0) ...[
                  TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'ابحث في الأذكار...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: p.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: AdhkarCategory.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final cat = AdhkarCategory.values[idx];
                        return ChoiceChip(
                          label: Text(cat.titleAr),
                          selected: cat == _category,
                          onSelected: (_) => setState(() => _category = cat),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final item in items) _buildDhikrCard(item, p),
                ] else ...[
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: tasbeehPhrases.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final tp = tasbeehPhrases[idx];
                        return ChoiceChip(
                          label: Text(tp.textAr),
                          selected: tp.id == c.tasbeehPhraseId,
                          onSelected: (_) => c.selectTasbeehPhrase(tp.id),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  RealisticMovingBeadsSabha(
                    count: c.tasbeehCount,
                    totalCount: c.tasbeehTotal,
                    target: c.currentTasbeehPhrase.defaultTarget,
                    palette: p,
                    onIncrement: () => c.incrementTasbeeh(),
                    onReset: () => c.resetTasbeeh(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReminderBanner(
      BuildContext context, AppController c, AlDanafPalette p) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DhikrReminderScreen(controller: c),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.primaryContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(Icons.notifications_active_rounded,
                color: p.onPrimaryContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تذكير الأذكار الدوري',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: p.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    c.dhikrReminderEnabled
                        ? 'مفعّل كل ${toArabicDigits(c.dhikrReminderInterval)} دقيقة'
                        : 'اضغط لضبط التذكير التلقائي بالأذكار',
                    style: TextStyle(
                      fontSize: 12,
                      color: p.onPrimaryContainer.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: p.onPrimaryContainer),
          ],
        ),
      ),
    );
  }

  Widget _buildDhikrCard(DhikrItem item, AlDanafPalette p) {
    final current = _progress[item.id] ?? 0;
    final done = current >= item.targetCount;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          if (!done) {
            setState(() => _progress[item.id] = current + 1);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.titleAr,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: p.primary,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: done ? const Color(0xFF15803D) : p.primaryContainer,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${toArabicDigits(current)} / ${toArabicDigits(item.targetCount)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: done ? Colors.white : p.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.textAr,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: _fontSize,
                  height: 1.8,
                  color: p.onBackground,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.sourceAr,
                style: TextStyle(fontSize: 11.5, color: p.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
