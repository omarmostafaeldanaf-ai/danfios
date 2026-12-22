import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';

class KhatmahScreen extends StatelessWidget {
  const KhatmahScreen({
    super.key,
    required this.controller,
    required this.onOpenQuranPage,
  });

  final AppController controller;
  final ValueChanged<int> onOpenQuranPage;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final plan = controller.khatmahPlan;
    final isTodayDone = plan.isTodayDone(controller.todayKey);

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(title: const Text('ختمة القرآن')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (_, _) => ListView(
          padding: const EdgeInsets.all(18),
          children: [
            if (!plan.isActive) ...[
              Text(
                'ابدأ خطة ختمة جديدة',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.onBackground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'اختر المدة المناسبة لك وسنحسب لك الورد اليومي تلقائياً.',
                style: TextStyle(color: p.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              for (final days in [15, 30, 60, 90])
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: p.primaryContainer,
                      foregroundColor: p.onPrimaryContainer,
                      child: Text(toArabicDigits(days)),
                    ),
                    title: Text('ختمة في ${toArabicDigits(days)} يوماً',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      'حوالي ${toArabicDigits((604 / days).ceil())} صفحة يومياً',
                    ),
                    trailing: FilledButton(
                      onPressed: () => controller.startKhatmah(days),
                      child: const Text('ابدأ'),
                    ),
                  ),
                ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: p.outline.withValues(alpha: 0.4)),
                ),
                child: Column(
                  children: [
                    Text(
                      plan.isCompleted
                          ? 'مبارك! أتممت الختمة المباركة 🎉'
                          : 'نسبة الإنجاز ${toArabicDigits(plan.progressPercent)}٪',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: p.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: plan.progressFraction,
                        minHeight: 10,
                        backgroundColor: p.outline.withValues(alpha: 0.25),
                        valueColor: AlwaysStoppedAnimation(p.primary),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ورد اليوم: من صفحة ${toArabicDigits(plan.todayFromPage)} إلى ${toArabicDigits(plan.todayToPage)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'المتبقي: ${toArabicDigits(plan.remainingPages)} صفحة • الأيام المنجزة: ${toArabicDigits(plan.completedDaysCount)}',
                      style: TextStyle(color: p.onSurfaceVariant, fontSize: 13),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              onOpenQuranPage(plan.todayFromPage);
                            },
                            icon: const Icon(Icons.menu_book_rounded),
                            label: const Text('اقرأ ورد اليوم'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: plan.isCompleted
                                ? null
                                : () => controller.completeTodayWird(),
                            icon: Icon(isTodayDone
                                ? Icons.check_circle_rounded
                                : Icons.done_all_rounded),
                            label: Text(
                                isTodayDone ? 'تم إنجاز اليوم' : 'تمت القراءة'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: controller.resetKhatmah,
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('إنهاء / إعادة تعيين الختمة'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
