import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';

class HijriCalendarScreen extends StatelessWidget {
  const HijriCalendarScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(title: const Text('التقويم الهجري والمناسبات')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (_, _) {
          final hijri =
              PrayerCalculator.formatHijriAr(dayOffset: controller.hijriOffset);
          final greg = PrayerCalculator.formatGregorianAr();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: p.primary,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Text(
                      hijri,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: p.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      greg,
                      style: TextStyle(
                        fontSize: 14,
                        color: p.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: () => controller
                              .setHijriOffset(controller.hijriOffset - 1),
                          icon: Icon(Icons.remove_circle_outline,
                              color: p.onPrimary),
                        ),
                        Text(
                          'تعديل الهجري: ${controller.hijriOffset >= 0 ? '+' : ''}${toArabicDigits(controller.hijriOffset)}',
                          style: TextStyle(
                              color: p.onPrimary, fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                          onPressed: () => controller
                              .setHijriOffset(controller.hijriOffset + 1),
                          icon: Icon(Icons.add_circle_outline,
                              color: p.onPrimary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'أبرز المناسبات الإسلامية',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: p.onBackground,
                ),
              ),
              const SizedBox(height: 10),
              ...PrayerCalculator.islamicEvents.map(
                (ev) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: p.primaryContainer,
                      foregroundColor: p.onPrimaryContainer,
                      child: Text(toArabicDigits(ev.hijriDay),
                          style: const TextStyle(fontSize: 13)),
                    ),
                    title: Text(ev.titleAr,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${toArabicDigits(ev.hijriDay)} ${PrayerCalculator.hijriMonthsAr[ev.hijriMonth - 1]} • ${ev.descriptionAr}',
                      style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
