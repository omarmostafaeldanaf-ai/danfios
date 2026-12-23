import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HomeFeatureShowcaseSection extends StatelessWidget {
  const HomeFeatureShowcaseSection({
    super.key,
    required this.palette,
    required this.onOpenOfflineDownloads,
    required this.onOpenAdhan,
  });

  final AlDanafPalette palette;
  final VoidCallback onOpenOfflineDownloads;
  final VoidCallback onOpenAdhan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'مزايا متكاملة',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: palette.onBackground,
          ),
        ),
        const SizedBox(height: 10),
        _ShowcaseCard(
          imagePath: 'assets/images/img_feature_offline.jpg',
          titleAr: 'التلاوات بدون إنترنت',
          subtitleAr: 'حمّل سور القرآن الكريم بصوت ٩ من كبار القراء واستمع أوفلاين',
          palette: palette,
          onTap: onOpenOfflineDownloads,
        ),
        const SizedBox(height: 10),
        _ShowcaseCard(
          imagePath: 'assets/images/img_feature_adhan.jpg',
          titleAr: 'تنبيهات الأذان والمؤذن',
          subtitleAr: 'اختر مؤذنك المفضل وفعّل تنبيهات الصلوات الخمس وتجربة الأذان',
          palette: palette,
          onTap: onOpenAdhan,
        ),
      ],
    );
  }
}

class _ShowcaseCard extends StatelessWidget {
  const _ShowcaseCard({
    required this.imagePath,
    required this.titleAr,
    required this.subtitleAr,
    required this.palette,
    required this.onTap,
  });

  final String imagePath;
  final String titleAr;
  final String subtitleAr;
  final AlDanafPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 120,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(imagePath, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.72),
                      Colors.black.withValues(alpha: 0.25),
                    ],
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      titleAr,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitleAr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
