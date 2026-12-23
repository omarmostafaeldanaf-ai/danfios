import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../services/mushaf_page_cache_service.dart';
import '../theme/app_theme.dart';
import 'islamic_ornaments.dart';

class MushafFontSetupScreen extends StatefulWidget {
  const MushafFontSetupScreen({
    super.key,
    required this.cacheService,
    required this.palette,
    required this.onContinueToApp,
    this.autoStartOnOpen = true,
  });

  final MushafPageCacheService cacheService;
  final AlDanafPalette palette;
  final VoidCallback onContinueToApp;
  final bool autoStartOnOpen;

  @override
  State<MushafFontSetupScreen> createState() => _MushafFontSetupScreenState();
}

class _MushafFontSetupScreenState extends State<MushafFontSetupScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.autoStartOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final st = widget.cacheService.state;
        if (!st.isComplete && !st.isDownloading) {
          widget.cacheService.downloadAllFonts();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return ListenableBuilder(
      listenable: widget.cacheService,
      builder: (context, _) {
        final st = widget.cacheService.state;
        return Scaffold(
          backgroundColor: p.background,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: p.tertiary.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: p.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            st.isComplete
                                ? Icons.check_circle_rounded
                                : Icons.menu_book_rounded,
                            size: 36,
                            color: p.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'خط مصحف المدينة الأصلي (QCF v2)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: p.onBackground,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          st.isComplete
                              ? 'تم تحميل جميع صفحات المصحف (٦٠٣ صفحة) بنجاح، ويعمل المصحف الآن بدون إنترنت بالكامل.'
                              : 'يتم تحميل خطوط مجمع الملك فهد لطباعة المصحف الشريف (٦٠٣ صفحة) ليظهر المصحف بالرسم العثماني الأصلي وبنظام ١٥ سطراً.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: p.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: st.progress,
                            minHeight: 10,
                            backgroundColor: p.surfaceContainerHigh,
                            color: p.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${toArabicDigits(st.downloadedCount)} / ${toArabicDigits(st.totalCount)} صفحة',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.primary,
                              ),
                            ),
                            Text(
                              '${toArabicDigits(st.percent)}٪',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        if (st.errorMessageAr != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            st.errorMessageAr!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFB3261E),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        if (st.isComplete)
                          SizedBox(
                            width: double.infinity,
                            child: PillButton(
                              text: 'الدخول إلى المصحف',
                              icon: Icons.check_rounded,
                              onClick: widget.onContinueToApp,
                            ),
                          )
                        else ...[
                          SizedBox(
                            width: double.infinity,
                            child: PillButton(
                              text: st.isDownloading
                                  ? 'إيقاف مؤقت'
                                  : (st.downloadedCount > 0
                                      ? 'استكمال التحميل'
                                      : 'بدء التحميل الآن'),
                              icon: st.isDownloading
                                  ? Icons.pause_rounded
                                  : Icons.download_rounded,
                              onClick: () {
                                if (st.isDownloading) {
                                  widget.cacheService.requestPause();
                                } else {
                                  widget.cacheService.downloadAllFonts();
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedPillButton(
                              text: 'تخطي الآن والدخول للبرنامج',
                              onClick: widget.onContinueToApp,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
