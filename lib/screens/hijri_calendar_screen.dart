import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';

class HijriCalendarScreen extends StatefulWidget {
  const HijriCalendarScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends State<HijriCalendarScreen> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final today = HijriCalendar.fromDate(
      DateTime.now().add(Duration(days: widget.controller.hijriOffset)),
    );
    _year = today.hYear;
    _month = today.hMonth;
  }

  void _stepMonth(int delta) {
    final total = _year * 12 + (_month - 1) + delta;
    setState(() {
      _year = total ~/ 12;
      _month = (total % 12 + 12) % 12 + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.palette;
        final probe = HijriCalendar()
          ..hYear = _year
          ..hMonth = _month
          ..hDay = 1;
        final daysInMonth = probe.lengthOfMonth;
        final firstGreg = probe.hijriToGregorian(_year, _month, 1);
        final todayHijri = HijriCalendar.fromDate(
          DateTime.now().add(Duration(days: c.hijriOffset)),
        );

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: p.background,
            appBar: AppBar(title: const Text('التقويم الهجري والمناسبات')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => _stepMonth(-1),
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Text(
                              '${probe.longMonthName} ${toArabicDigits(_year)} هـ',
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: p.primary,
                              ),
                            ),
                            IconButton(
                              onPressed: () => _stepMonth(1),
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: daysInMonth,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                          ),
                          itemBuilder: (_, idx) {
                            final day = idx + 1;
                            final isToday = _year == todayHijri.hYear &&
                                _month == todayHijri.hMonth &&
                                day == todayHijri.hDay;
                            final isWhite = day >= 13 && day <= 15;
                            final g = firstGreg.add(Duration(days: idx));
                            return Container(
                              decoration: BoxDecoration(
                                color: isToday
                                    ? p.primary
                                    : (isWhite
                                        ? p.tertiary.withValues(alpha: 0.16)
                                        : p.surfaceContainer),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    toArabicDigits(day),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: isToday
                                          ? p.onPrimary
                                          : p.onBackground,
                                    ),
                                  ),
                                  Text(
                                    toArabicDigits(g.day),
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      color: isToday
                                          ? p.onPrimary.withValues(alpha: 0.8)
                                          : p.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('تعديل التاريخ الهجري:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () =>
                                  c.setHijriOffset(c.hijriOffset - 1),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('${toArabicDigits(c.hijriOffset)} يوم'),
                            IconButton(
                              onPressed: () =>
                                  c.setHijriOffset(c.hijriOffset + 1),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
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
