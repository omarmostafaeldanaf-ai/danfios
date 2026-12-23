import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import '../widgets/islamic_ornaments.dart';

class KhatmahScreen extends StatefulWidget {
  const KhatmahScreen({
    super.key,
    required this.controller,
    required this.onOpenQuranPage,
  });

  final AppController controller;
  final ValueChanged<int> onOpenQuranPage;

  @override
  State<KhatmahScreen> createState() => _KhatmahScreenState();
}

class _KhatmahScreenState extends State<KhatmahScreen> {
  int _draftDays = 30;

  @override
  void initState() {
    super.initState();
    _draftDays = widget.controller.khatmahPlan.targetDays;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.palette;
        final k = c.khatmahPlan;
        final doneToday = k.isTodayDone(c.todayKey);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: p.background,
            appBar: AppBar(title: const Text('مخطط الختمة والعلامات')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          k.isCompleted
                              ? 'مبارك إتمام الختمة!'
                              : 'ورد اليوم: صفحة ${toArabicDigits(k.todayFromPage)} إلى ${toArabicDigits(k.todayToPage)}',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: p.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${toArabicDigits(k.dailyPages)} صفحة يومياً • ${k.dailyQuartersLabelAr}',
                          style: TextStyle(color: p.onSurfaceVariant),
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: k.progressFraction,
                          minHeight: 8,
                          color: p.primary,
                          backgroundColor: p.surfaceContainerHigh,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: PillButton(
                                text: 'قراءة الورد',
                                icon: Icons.auto_stories_rounded,
                                onClick: () {
                                  Navigator.pop(context);
                                  widget.onOpenQuranPage(k.todayFromPage);
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedPillButton(
                                text: doneToday ? 'تم اليوم ✓' : 'أتممت الورد',
                                onClick: () {
                                  if (!doneToday) c.completeTodayWird();
                                },
                              ),
                            ),
                          ],
                        ),
                        if (k.isActive) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => c.resetKhatmah(),
                            child: const Text('إلغاء الختمة الحالية'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تحديد مدة الختمة: ${toArabicDigits(_draftDays)} يوماً',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [7, 15, 30, 45, 60].map((d) {
                            return ChoiceChip(
                              label: Text('${toArabicDigits(d)} يوم'),
                              selected: _draftDays == d,
                              onSelected: (_) => setState(() => _draftDays = d),
                            );
                          }).toList(),
                        ),
                        Slider(
                          value: _draftDays.toDouble(),
                          min: 5,
                          max: 120,
                          onChanged: (v) =>
                              setState(() => _draftDays = v.round()),
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: PillButton(
                            text:
                                'بدء ختمة جديدة (${toArabicDigits(_draftDays)} يوماً)',
                            onClick: () => c.startKhatmah(_draftDays),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'العلامات المتعددة',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: p.onBackground,
                  ),
                ),
                const SizedBox(height: 8),
                for (final slot in BookmarkSlot.values)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(slot.labelAr,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        c.multiBookmarks.get(slot) == null
                            ? slot.descriptionAr
                            : '${c.multiBookmarks.get(slot)!.surahName} • آية ${toArabicDigits(c.multiBookmarks.get(slot)!.ayahNumberInSurah)} (ص ${toArabicDigits(c.multiBookmarks.get(slot)!.page)})',
                      ),
                      trailing: c.multiBookmarks.get(slot) != null
                          ? const Icon(Icons.arrow_forward_ios_rounded,
                              size: 16)
                          : null,
                      onTap: c.multiBookmarks.get(slot) != null
                          ? () {
                              Navigator.pop(context);
                              widget.onOpenQuranPage(
                                  c.multiBookmarks.get(slot)!.page);
                            }
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
