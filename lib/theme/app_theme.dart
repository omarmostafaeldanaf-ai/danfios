import 'package:flutter/material.dart';

enum AppThemeStyle {
  beigeOlive(
    id: 'beige_olive',
    titleAr: 'الورق الزيتي',
    subtitleAr: 'بيج دافئ وزيتي كلاسيكي',
    isDark: false,
  ),
  andalusTeal(
    id: 'andalus_teal',
    titleAr: 'الفيروز الأندلسي',
    subtitleAr: 'عاجي ناعم وفيروزي هادئ',
    isDark: false,
  ),
  meccaBurgundy(
    id: 'mecca_burgundy',
    titleAr: 'العنّابي المكي',
    subtitleAr: 'لؤلؤي دافئ وعنّابي مذهّب',
    isDark: false,
  ),
  blackEmerald(
    id: 'black_emerald',
    titleAr: 'الليلي الزمردي',
    subtitleAr: 'أسود مريح وأخضر زمردي',
    isDark: true,
  ),
  royalNavyGold(
    id: 'royal_navy_gold',
    titleAr: 'الكحلي الملكي',
    subtitleAr: 'أزرق ليلي عميق وذهبي',
    isDark: true,
  ),
  haramForest(
    id: 'haram_forest',
    titleAr: 'سجاد الروضة',
    subtitleAr: 'أخضر مسجدي عميق وذهبي',
    isDark: true,
  );

  const AppThemeStyle({
    required this.id,
    required this.titleAr,
    required this.subtitleAr,
    required this.isDark,
  });

  final String id;
  final String titleAr;
  final String subtitleAr;
  final bool isDark;

  static AppThemeStyle fromId(String? id) {
    return AppThemeStyle.values.firstWhere(
      (e) => e.id == id,
      orElse: () => AppThemeStyle.beigeOlive,
    );
  }
}

class AlDanafPalette {
  const AlDanafPalette({
    required this.style,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.tertiary,
    required this.onBackground,
    required this.onSurfaceVariant,
    required this.outline,
    required this.mushafPaper,
    required this.mushafFrame,
    required this.mushafHighlight,
    required this.bannerAsset,
    required this.scrimTop,
    required this.scrimMid,
    required this.heroSubtitle,
    required this.hijriText,
    required this.hijriPillBg,
    required this.hijriPillBorder,
  });

  final AppThemeStyle style;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color tertiary;
  final Color onBackground;
  final Color onSurfaceVariant;
  final Color outline;
  final Color mushafPaper;
  final Color mushafFrame;
  final Color mushafHighlight;
  final String bannerAsset;
  final Color scrimTop;
  final Color scrimMid;
  final Color heroSubtitle;
  final Color hijriText;
  final Color hijriPillBg;
  final Color hijriPillBorder;

  bool get isDark => brightness == Brightness.dark;

  static AlDanafPalette of(AppThemeStyle style) {
    switch (style) {
      case AppThemeStyle.beigeOlive:
        return const AlDanafPalette(
          style: AppThemeStyle.beigeOlive,
          brightness: Brightness.light,
          background: Color(0xFFF4EFE1),
          surface: Color(0xFFFAF6EB),
          surfaceContainer: Color(0xFFECE4D0),
          surfaceContainerHigh: Color(0xFFE3D9C0),
          primary: Color(0xFF4B5E26),
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFFD5E3B3),
          onPrimaryContainer: Color(0xFF1A2308),
          secondary: Color(0xFF6B7743),
          tertiary: Color(0xFF8C7335),
          onBackground: Color(0xFF1F2316),
          onSurfaceVariant: Color(0xFF565B46),
          outline: Color(0xFFB5AF96),
          mushafPaper: Color(0xFFFFFBF0),
          mushafFrame: Color(0xFF8C7335),
          mushafHighlight: Color(0x334B5E26),
          bannerAsset: 'assets/images/img_home_banner.jpg',
          scrimTop: Color(0xC2131B0B),
          scrimMid: Color(0x88243016),
          heroSubtitle: Color(0xFFDCE8BC),
          hijriText: Color(0xFFF7E4A6),
          hijriPillBg: Color(0xD61A2611),
          hijriPillBorder: Color(0xAAE5C467),
        );
      case AppThemeStyle.andalusTeal:
        return const AlDanafPalette(
          style: AppThemeStyle.andalusTeal,
          brightness: Brightness.light,
          background: Color(0xFFF0F6F5),
          surface: Color(0xFFF9FDFC),
          surfaceContainer: Color(0xFFE1ECEA),
          surfaceContainerHigh: Color(0xFFD2E2DF),
          primary: Color(0xFF0E6B64),
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFFBEEAE5),
          onPrimaryContainer: Color(0xFF062E2A),
          secondary: Color(0xFF3E7B75),
          tertiary: Color(0xFF9A6D38),
          onBackground: Color(0xFF102422),
          onSurfaceVariant: Color(0xFF47605D),
          outline: Color(0xFF9CB4B0),
          mushafPaper: Color(0xFFFAFDFC),
          mushafFrame: Color(0xFF0E6B64),
          mushafHighlight: Color(0x2E0E6B64),
          bannerAsset: 'assets/images/img_home_banner_andalus.jpg',
          scrimTop: Color(0xC8052321),
          scrimMid: Color(0x8E0B3B37),
          heroSubtitle: Color(0xFFC2F0EB),
          hijriText: Color(0xFFCFFAF5),
          hijriPillBg: Color(0xDB062F2C),
          hijriPillBorder: Color(0xAA68DDD1),
        );
      case AppThemeStyle.meccaBurgundy:
        return const AlDanafPalette(
          style: AppThemeStyle.meccaBurgundy,
          brightness: Brightness.light,
          background: Color(0xFFF8F1EE),
          surface: Color(0xFFFFF9F7),
          surfaceContainer: Color(0xFFEEE0DB),
          surfaceContainerHigh: Color(0xFFE4D1CA),
          primary: Color(0xFF7B283B),
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFFF5D0D8),
          onPrimaryContainer: Color(0xFF380B16),
          secondary: Color(0xFF8F4957),
          tertiary: Color(0xFFA67B33),
          onBackground: Color(0xFF28171A),
          onSurfaceVariant: Color(0xFF664B50),
          outline: Color(0xFFC2A8A3),
          mushafPaper: Color(0xFFFFFAF7),
          mushafFrame: Color(0xFFA67B33),
          mushafHighlight: Color(0x2B7B283B),
          bannerAsset: 'assets/images/img_home_banner_burgundy.jpg',
          scrimTop: Color(0xCC2C0B15),
          scrimMid: Color(0x904A1424),
          heroSubtitle: Color(0xFFF6D6DC),
          hijriText: Color(0xFFFCE2C4),
          hijriPillBg: Color(0xDC3C0E1B),
          hijriPillBorder: Color(0xAAE2B37E),
        );
      case AppThemeStyle.blackEmerald:
        return const AlDanafPalette(
          style: AppThemeStyle.blackEmerald,
          brightness: Brightness.dark,
          background: Color(0xFF070B08),
          surface: Color(0xFF0E1510),
          surfaceContainer: Color(0xFF152018),
          surfaceContainerHigh: Color(0xFF1D2B21),
          primary: Color(0xFF22C55E),
          onPrimary: Color(0xFF03210E),
          primaryContainer: Color(0xFF0E4423),
          onPrimaryContainer: Color(0xFFA7F3C0),
          secondary: Color(0xFF4ADE80),
          tertiary: Color(0xFFD4AF37),
          onBackground: Color(0xFFEBF5EE),
          onSurfaceVariant: Color(0xFF9AB2A1),
          outline: Color(0xFF2B3E31),
          mushafPaper: Color(0xFF0F1711),
          mushafFrame: Color(0xFF22C55E),
          mushafHighlight: Color(0x3322C55E),
          bannerAsset: 'assets/images/img_home_banner_night.jpg',
          scrimTop: Color(0xB8040B06),
          scrimMid: Color(0x7A09180E),
          heroSubtitle: Color(0xFFB3F2C9),
          hijriText: Color(0xFFBBF7D0),
          hijriPillBg: Color(0xDE0B2616),
          hijriPillBorder: Color(0xAA34D399),
        );
      case AppThemeStyle.royalNavyGold:
        return const AlDanafPalette(
          style: AppThemeStyle.royalNavyGold,
          brightness: Brightness.dark,
          background: Color(0xFF070B14),
          surface: Color(0xFF0F1626),
          surfaceContainer: Color(0xFF162036),
          surfaceContainerHigh: Color(0xFF1F2D49),
          primary: Color(0xFFE5BD52),
          onPrimary: Color(0xFF251B00),
          primaryContainer: Color(0xFF25375C),
          onPrimaryContainer: Color(0xFFF6E3A6),
          secondary: Color(0xFF7DB0EC),
          tertiary: Color(0xFF56C2C7),
          onBackground: Color(0xFFECF1FA),
          onSurfaceVariant: Color(0xFF9FB0CE),
          outline: Color(0xFF334466),
          mushafPaper: Color(0xFF0D1422),
          mushafFrame: Color(0xFFE5BD52),
          mushafHighlight: Color(0x33E5BD52),
          bannerAsset: 'assets/images/img_home_banner_navy.jpg',
          scrimTop: Color(0xBF050A18),
          scrimMid: Color(0x820D1B3B),
          heroSubtitle: Color(0xFFC5DAF7),
          hijriText: Color(0xFFFCE38A),
          hijriPillBg: Color(0xE0112246),
          hijriPillBorder: Color(0xB3E5BD52),
        );
      case AppThemeStyle.haramForest:
        return const AlDanafPalette(
          style: AppThemeStyle.haramForest,
          brightness: Brightness.dark,
          background: Color(0xFF07120E),
          surface: Color(0xFF0C1D17),
          surfaceContainer: Color(0xFF122A22),
          surfaceContainerHigh: Color(0xFF19382D),
          primary: Color(0xFF3FD09B),
          onPrimary: Color(0xFF042419),
          primaryContainer: Color(0xFF144B38),
          onPrimaryContainer: Color(0xFFB7F6DF),
          secondary: Color(0xFF6FE2B7),
          tertiary: Color(0xFFE8C468),
          onBackground: Color(0xFFE9F5F0),
          onSurfaceVariant: Color(0xFF98BCB0),
          outline: Color(0xFF294D40),
          mushafPaper: Color(0xFF0A1914),
          mushafFrame: Color(0xFFE8C468),
          mushafHighlight: Color(0x333FD09B),
          bannerAsset: 'assets/images/img_home_banner_forest.jpg',
          scrimTop: Color(0xBC04130D),
          scrimMid: Color(0x7E09291E),
          heroSubtitle: Color(0xFFBDF5DF),
          hijriText: Color(0xFFF5E3A8),
          hijriPillBg: Color(0xE00C2E22),
          hijriPillBorder: Color(0xB3E8C468),
        );
    }
  }

  ThemeData toThemeData() {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onPrimary,
      tertiary: tertiary,
      onTertiary: onPrimary,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: surface,
      onSurface: onBackground,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      fontFamily: 'Cairo',
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onBackground,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: onBackground,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: outline.withValues(alpha: 0.35)),
        ),
      ),
    );
  }
}
