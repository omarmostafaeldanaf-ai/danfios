import 'package:flutter/material.dart';
import '../models/prayer_models.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات والسمات')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (_, _) {
          final p = controller.palette;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'سمات التطبيق (٦ سمات)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: p.onBackground,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.7,
                children: AppThemeStyle.values.map((style) {
                  final spec = AlDanafPalette.of(style);
                  final selected = style == controller.themeStyle;
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => controller.setTheme(style),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: spec.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? spec.primary : spec.outline,
                          width: selected ? 2.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: spec.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: spec.tertiary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const Spacer(),
                              if (selected)
                                Icon(Icons.check_circle_rounded,
                                    size: 18, color: spec.primary),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            style.titleAr,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: spec.onBackground,
                            ),
                          ),
                          Text(
                            style.subtitleAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: spec.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              Text(
                'حساب مواقيت الصلاة',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: p.onBackground,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<CalculationMethod>(
                initialValue: controller.calcMethod,
                decoration: InputDecoration(
                  labelText: 'طريقة الحساب',
                  filled: true,
                  fillColor: p.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: CalculationMethod.values
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(m.nameAr, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) controller.setCalculationMethod(v);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Madhab>(
                initialValue: controller.madhab,
                decoration: InputDecoration(
                  labelText: 'المذهب (وقت العصر)',
                  filled: true,
                  fillColor: p.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: Madhab.values
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(m.nameAr, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) controller.setMadhab(v);
                },
              ),
              const SizedBox(height: 22),
              Text(
                'حجم خط المصحف: ${toArabicDigits(controller.quranFontSize.round())}',
                style: TextStyle(color: p.onBackground, fontWeight: FontWeight.w600),
              ),
              Slider(
                value: controller.quranFontSize,
                min: 17,
                max: 34,
                divisions: 17,
                onChanged: controller.setQuranFontSize,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'تطبيق الدنف — نسخة Flutter لـ iPhone و Android (تمت إزالة ميزة الـ Widget بناءً على طلبك).',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: p.onSurfaceVariant),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
