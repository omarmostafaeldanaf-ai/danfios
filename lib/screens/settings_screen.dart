import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_ornaments.dart';
import '../widgets/mushaf_font_setup_screen.dart';
import '../widgets/quran_font_weight_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ListenableBuilder(
      listenable: Listenable.merge([c, c.mushafCache]),
      builder: (context, _) {
        final p = c.palette;
        final fontState = c.mushafCache.state;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: p.background,
            appBar: AppBar(title: const Text('إعدادات البرنامج')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مظهر وألوان البرنامج',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: p.onBackground,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppThemeStyle.values.map((style) {
                            return ChoiceChip(
                              label: Text(style.titleAr),
                              selected: c.themeStyle == style,
                              onSelected: (_) => c.setTheme(style),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'إعدادات القرآن الكريم',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: p.onBackground,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SegmentedButton<QuranReadMode>(
                          segments: QuranReadMode.values
                              .map((m) => ButtonSegment(
                                  value: m, label: Text(m.labelAr)))
                              .toList(),
                          selected: {c.quranReadMode},
                          onSelectionChanged: (s) =>
                              c.setQuranReadMode(s.first),
                        ),
                        const SizedBox(height: 12),
                        Text(
                            'حجم خط المصحف: ${toArabicDigits(c.quranFontSize.round())}'),
                        Slider(
                          value: c.quranFontSize,
                          min: 16,
                          max: 34,
                          onChanged: (v) => c.setQuranFontSize(v),
                        ),
                        const SizedBox(height: 6),
                        const Text('وزن خط المصحف:'),
                        const SizedBox(height: 8),
                        QuranFontWeightSelector(
                          selectedWeight: c.quranFontWeight,
                          onSelectWeight: (w) => c.setQuranFontWeight(w),
                          palette: p,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'خط مصحف المدينة (QCF v2)',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: p.onBackground,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          fontState.isComplete
                              ? 'جميع صفحات المصحف (٦٠٣ صفحة) محفوظة وتعمل أوفلاين.'
                              : 'تم تحميل ${toArabicDigits(fontState.downloadedCount)} من ${toArabicDigits(fontState.totalCount)} صفحة.',
                          style: TextStyle(color: p.onSurfaceVariant),
                        ),
                        if (!fontState.isComplete) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: PillButton(
                              text: 'إدارة وتحميل خطوط المصحف',
                              icon: Icons.download_rounded,
                              onClick: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => MushafFontSetupScreen(
                                    cacheService: c.mushafCache,
                                    palette: p,
                                    autoStartOnOpen: false,
                                    onContinueToApp: () =>
                                        Navigator.pop(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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
