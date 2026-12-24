import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/home_feature_showcase.dart';
import '../widgets/share_card_sheet.dart';
import 'dhikr_reminder_screen.dart';
import 'hadith_screen.dart';
import 'hijri_calendar_screen.dart';
import 'khatmah_screen.dart';
import 'offline_downloads_screen.dart';
import 'qibla_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
    required this.onOpenQuranPage,
  });

  final AppController controller;
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<int> onOpenQuranPage;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.palette;
        final hijri = HijriCalendar.fromDate(
          DateTime.now().add(Duration(days: c.hijriOffset)),
        );
        final hijriLabel =
            '${toArabicDigits(hijri.hDay)} ${hijri.longMonthName} ${toArabicDigits(hijri.hYear)} هـ';
        final next = c.nextPrayer;
        final rem = c.timeUntilNextPrayer;
        final remStr =
            '${toArabicDigits(rem.inHours)}:${toArabicDigits((rem.inMinutes % 60).toString().padLeft(2, '0'))}:${toArabicDigits((rem.inSeconds % 60).toString().padLeft(2, '0'))}';
        final inspiration =
            dailyInspirations[DateTime.now().day % dailyInspirations.length];

        return Scaffold(
          backgroundColor: p.background,
          body: ListView(
            padding: const EdgeInsets.only(bottom: 110),
            children: [
              _buildHero(context, c, p, hijriLabel, next?.type.nameAr ?? '',
                  next?.formatted12h() ?? '', remStr),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPrayerStrip(c, p),
                    const SizedBox(height: 16),
                    _buildPillarDock(context, c, p),
                    const SizedBox(height: 16),
                    _buildKhatmahAndBookmarksCard(context, c, p),
                    const SizedBox(height: 16),
                    _buildDailyInspirationCard(context, p, inspiration),
                    const SizedBox(height: 16),
                    HomeFeatureShowcaseSection(
                      palette: p,
                      onOpenOfflineDownloads: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => OfflineDownloadsScreen(controller: c),
                        ),
                      ),
                      onOpenAdhan: () => onNavigateTab(2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHero(
    BuildContext context,
    AppController c,
    AlDanafPalette p,
    String hijriLabel,
    String nextName,
    String nextTime,
    String remStr,
  ) {
    final topInset = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 215 + topInset,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(p.bannerAsset, fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [p.scrimTop, p.scrimMid],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'الدنف',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => HijriCalendarScreen(controller: c),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: p.hijriPillBg,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: p.hijriPillBorder),
                          ),
                          child: Text(
                            hijriLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: p.hijriText,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SettingsScreen(controller: c),
                          ),
                        ),
                        icon: const Icon(Icons.settings_rounded,
                            color: Colors.white),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'الصلاة القادمة: $nextName',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: p.heroSubtitle,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                nextTime,
                                style: const TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('المتبقي',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 11)),
                            Text(
                              remStr,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerStrip(AppController c, AlDanafPalette p) {
    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: c.todayPrayers.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, idx) {
          final pr = c.todayPrayers[idx];
          return Container(
            width: 84,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: pr.isNext ? p.primaryContainer : p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: pr.isNext
                    ? p.primary
                    : p.outline.withValues(alpha: 0.28),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  pr.type.nameAr,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: pr.isNext ? p.onPrimaryContainer : p.onBackground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  pr.formatted12h(),
                  style: TextStyle(
                    fontSize: 11,
                    color: pr.isNext ? p.primary : p.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPillarDock(
      BuildContext context, AppController c, AlDanafPalette p) {
    final items = [
      ('المصحف', Icons.menu_book_rounded, () => onOpenQuranPage(c.bookmark.page)),
      (
        'الحديث',
        Icons.auto_stories_rounded,
        () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => HadithScreen(controller: c)))
      ),
      ('الأذكار', Icons.auto_awesome_rounded, () => onNavigateTab(3)),
      (
        'القبلة',
        Icons.explore_rounded,
        () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => QiblaScreen(controller: c)))
      ),
      (
        'الختمة',
        Icons.track_changes_rounded,
        () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => KhatmahScreen(
                controller: c, onOpenQuranPage: onOpenQuranPage)))
      ),
      (
        'التقويم',
        Icons.calendar_month_rounded,
        () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => HijriCalendarScreen(controller: c)))
      ),
      (
        'التحميلات',
        Icons.download_for_offline_rounded,
        () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => OfflineDownloadsScreen(controller: c)))
      ),
      (
        'تذكير الذكر',
        Icons.notifications_active_rounded,
        () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => DhikrReminderScreen(controller: c)))
      ),
    ];

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (_, idx) {
        final (label, icon, onTap) = items[idx];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.outline.withValues(alpha: 0.25)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: p.primary, size: 24),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: p.onBackground),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildKhatmahAndBookmarksCard(
      BuildContext context, AppController c, AlDanafPalette p) {
    final bm = c.bookmark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'متابعة القراءة والختمة',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: p.onBackground,
                  ),
                ),
                TextButton(
                  onPressed: () => onOpenQuranPage(bm.page),
                  child: const Text('فتح المصحف'),
                ),
              ],
            ),
            Text(
              'آخر موضع: ${bm.surahName} • آية ${toArabicDigits(bm.ayahNumberInSurah)} (ص ${toArabicDigits(bm.page)})',
              style: TextStyle(fontSize: 13, color: p.primary),
            ),
            if (c.khatmahPlan.isActive) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: c.khatmahPlan.progressFraction,
                color: p.primary,
                backgroundColor: p.surfaceContainerHigh,
              ),
              const SizedBox(height: 4),
              Text(
                'الختمة: ${toArabicDigits(c.khatmahPlan.progressPercent)}٪ • ورد اليوم ص ${toArabicDigits(c.khatmahPlan.todayFromPage)} - ${toArabicDigits(c.khatmahPlan.todayToPage)}',
                style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDailyInspirationCard(
      BuildContext context, AlDanafPalette p, DailyInspirationItem item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.titleAr,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: p.primary,
                  ),
                ),
                IconButton(
                  onPressed: () => showShareCardPreviewSheet(
                    context,
                    palette: p,
                    payload: item.isQuran
                        ? ShareCardPayload.ayah(
                            titleAr: item.titleAr,
                            mainTextAr: item.mainTextAr,
                            footerPrimaryAr: item.sourceAr,
                            footerSecondaryAr: '',
                            noteTextAr: item.subNoteAr,
                          )
                        : ShareCardPayload.hadith(
                            titleAr: item.titleAr,
                            mainTextAr: item.mainTextAr,
                            footerPrimaryAr: item.sourceAr,
                            footerSecondaryAr: '',
                            noteTextAr: item.subNoteAr,
                          ),
                  ),
                  icon: Icon(Icons.share_rounded, color: p.primary),
                ),
              ],
            ),
            Text(
              item.mainTextAr,
              style: TextStyle(
                fontFamily: item.isQuran ? 'AmiriQuran' : 'Amiri',
                fontSize: 19,
                height: 1.75,
                color: p.onBackground,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.sourceAr,
              style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
