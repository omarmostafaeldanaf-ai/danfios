import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import 'dhikr_reminder_screen.dart';
import 'hadith_screen.dart';
import 'hijri_calendar_screen.dart';
import 'khatmah_screen.dart';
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
    final p = controller.palette;
    final next = controller.nextPrayer;
    final hijri = PrayerCalculator.formatHijriAr(dayOffset: controller.hijriOffset);
    final greg = PrayerCalculator.formatGregorianAr();

    return Scaffold(
      backgroundColor: p.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _HeroBanner(
              palette: p,
              cityName: controller.cityName,
              hijriDate: hijri,
              gregorianDate: greg,
              onToggleTheme: () {
                final styles = AppThemeStyle.values;
                final nextIdx =
                    (styles.indexOf(controller.themeStyle) + 1) % styles.length;
                controller.setTheme(styles[nextIdx]);
              },
              onOpenSettings: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(controller: controller),
                ),
              ),
              onOpenCalendar: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => HijriCalendarScreen(controller: controller),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Next Prayer Card
                if (next != null)
                  _NextPrayerCard(
                    palette: p,
                    prayerName: next.type.nameAr,
                    timeText: next.formatted12h(),
                    remainingText: PrayerCalculator.formatRemaining(
                      controller.timeUntilNextPrayer,
                    ),
                    onTap: () => onNavigateTab(2),
                  ),
                const SizedBox(height: 14),

                // Continue Reading Card
                _ContinueReadingCard(
                  palette: p,
                  bookmark: controller.bookmark,
                  onTap: () => onOpenQuranPage(controller.bookmark.page),
                ),
                const SizedBox(height: 14),

                // Khatmah Progress Card
                if (controller.khatmahPlan.isActive) ...[
                  _KhatmahBannerCard(
                    palette: p,
                    plan: controller.khatmahPlan,
                    onOpenKhatmah: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => KhatmahScreen(
                          controller: controller,
                          onOpenQuranPage: onOpenQuranPage,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ] else
                  const SizedBox(height: 4),

                Text(
                  'أقسام التطبيق',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.onBackground,
                  ),
                ),
                const SizedBox(height: 10),

                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.02,
                  children: [
                    _QuickTile(
                      palette: p,
                      icon: Icons.menu_book_rounded,
                      label: 'المصحف',
                      onTap: () => onNavigateTab(1),
                    ),
                    _QuickTile(
                      palette: p,
                      icon: Icons.access_time_filled_rounded,
                      label: 'المواقيت والأذان',
                      onTap: () => onNavigateTab(2),
                    ),
                    _QuickTile(
                      palette: p,
                      icon: Icons.explore_rounded,
                      label: 'اتجاه القبلة',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => QiblaScreen(controller: controller),
                        ),
                      ),
                    ),
                    _QuickTile(
                      palette: p,
                      icon: Icons.auto_awesome_rounded,
                      label: 'الأذكار والسبحة',
                      onTap: () => onNavigateTab(3),
                    ),
                    _QuickTile(
                      palette: p,
                      icon: Icons.radio_rounded,
                      label: 'الإذاعة',
                      onTap: () => onNavigateTab(4),
                    ),
                    _QuickTile(
                      palette: p,
                      icon: Icons.library_books_rounded,
                      label: 'الحديث الشريف',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HadithScreen(controller: controller),
                        ),
                      ),
                    ),
                    _QuickTile(
                      palette: p,
                      icon: Icons.track_changes_rounded,
                      label: 'ختمة القرآن',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => KhatmahScreen(
                            controller: controller,
                            onOpenQuranPage: onOpenQuranPage,
                          ),
                        ),
                      ),
                    ),
                    _QuickTile(
                      palette: p,
                      icon: Icons.calendar_month_rounded,
                      label: 'التقويم الهجري',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              HijriCalendarScreen(controller: controller),
                        ),
                      ),
                    ),
                    _QuickTile(
                      palette: p,
                      icon: Icons.notifications_active_rounded,
                      label: 'تذكير الذكر',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              DhikrReminderScreen(controller: controller),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (controller.activeRadioStation != null &&
                    controller.isAudioPlaying)
                  _NowPlayingBanner(
                    palette: p,
                    title: controller.activeRadioStation!.nameAr,
                    onTap: () => onNavigateTab(4),
                    onStop: () => controller.stopAudio(),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.palette,
    required this.cityName,
    required this.hijriDate,
    required this.gregorianDate,
    required this.onToggleTheme,
    required this.onOpenSettings,
    required this.onOpenCalendar,
  });

  final AlDanafPalette palette;
  final String cityName;
  final String hijriDate;
  final String gregorianDate;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 235,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(28),
            ),
            child: Image.asset(
              palette.bannerAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: palette.primary),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  palette.scrimTop,
                  palette.scrimMid,
                  palette.scrimTop.withValues(alpha: 0.92),
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الدنف',
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              cityName,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: palette.heroSubtitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onToggleTheme,
                        tooltip: 'تغيير السمة',
                        icon: Icon(
                          Icons.palette_outlined,
                          color: palette.hijriText,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: palette.hijriPillBg,
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        onPressed: onOpenSettings,
                        tooltip: 'الإعدادات',
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: palette.hijriPillBg,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onOpenCalendar,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: palette.hijriPillBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.hijriPillBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.nights_stay_outlined,
                            size: 16,
                            color: palette.hijriText,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            hijriDate,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: palette.hijriText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    gregorianDate,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Colors.white70,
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
}

class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard({
    required this.palette,
    required this.prayerName,
    required this.timeText,
    required this.remainingText,
    required this.onTap,
  });

  final AlDanafPalette palette;
  final String prayerName;
  final String timeText;
  final String remainingText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              palette.primary,
              palette.primary.withValues(alpha: 0.85),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: palette.primary.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الصلاة القادمة',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: palette.onPrimary.withValues(alpha: 0.82),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$prayerName  •  $timeText',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: palette.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Text(
                    'متبقي',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: palette.onPrimary.withValues(alpha: 0.85),
                    ),
                  ),
                  Text(
                    remainingText,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: palette.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueReadingCard extends StatelessWidget {
  const _ContinueReadingCard({
    required this.palette,
    required this.bookmark,
    required this.onTap,
  });

  final AlDanafPalette palette;
  final QuranBookmark bookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.outline.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: palette.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.bookmark_rounded,
                color: palette.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'متابعة التلاوة',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${bookmark.surahName} • آية ${toArabicDigits(bookmark.ayahNumberInSurah)} (ص ${toArabicDigits(bookmark.page)})',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: palette.onBackground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 16,
              color: palette.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _KhatmahBannerCard extends StatelessWidget {
  const _KhatmahBannerCard({
    required this.palette,
    required this.plan,
    required this.onOpenKhatmah,
  });

  final AlDanafPalette palette;
  final KhatmahPlan plan;
  final VoidCallback onOpenKhatmah;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpenKhatmah,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.surfaceContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'تقدم الختمة (${toArabicDigits(plan.progressPercent)}٪)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: palette.onBackground,
                  ),
                ),
                Text(
                  'ورد اليوم: ص ${toArabicDigits(plan.todayFromPage)}–${toArabicDigits(plan.todayToPage)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: plan.progressFraction,
                minHeight: 7,
                backgroundColor: palette.outline.withValues(alpha: 0.25),
                valueColor: AlwaysStoppedAnimation(palette.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AlDanafPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.outline.withValues(alpha: 0.35)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: palette.primaryContainer.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: palette.onPrimaryContainer, size: 22),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: palette.onBackground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NowPlayingBanner extends StatelessWidget {
  const _NowPlayingBanner({
    required this.palette,
    required this.title,
    required this.onTap,
    required this.onStop,
  });

  final AlDanafPalette palette;
  final String title;
  final VoidCallback onTap;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: palette.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(Icons.graphic_eq_rounded, color: palette.onPrimaryContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'يبث الآن: $title',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.onPrimaryContainer,
                ),
              ),
            ),
            IconButton(
              onPressed: onStop,
              icon: Icon(Icons.stop_circle_outlined,
                  color: palette.onPrimaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}
