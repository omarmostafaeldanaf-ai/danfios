import 'package:flutter/material.dart';
import '../models/prayer_models.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import 'qibla_screen.dart';

class AdhanScreen extends StatelessWidget {
  const AdhanScreen({super.key, required this.controller});
  final AppController controller;

  void _pickCity(BuildContext context) {
    final p = controller.palette;
    showModalBottomSheet(
      context: context,
      backgroundColor: p.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (_, sc) => ListView.builder(
          controller: sc,
          padding: const EdgeInsets.all(16),
          itemCount: presetCities.length,
          itemBuilder: (_, idx) {
            final city = presetCities[idx];
            final selected = city.nameAr == controller.cityName;
            return ListTile(
              title: Text(city.nameAr,
                  style: TextStyle(
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.normal)),
              trailing: selected
                  ? Icon(Icons.check_circle_rounded, color: p.primary)
                  : null,
              onTap: () {
                controller.setCity(city);
                Navigator.pop(ctx);
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final next = controller.nextPrayer;

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        title: const Text('مواقيت الصلاة والأذان'),
        actions: [
          IconButton(
            tooltip: 'اتجاه القبلة',
            icon: const Icon(Icons.explore_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => QiblaScreen(controller: controller),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Location & Next Prayer Header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              image: const DecorationImage(
                image: AssetImage('assets/images/img_adhan_background.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  Colors.black.withValues(alpha: 0.72),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: Colors.white, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        controller.cityName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: controller.isLocating
                          ? null
                          : () async {
                              final err =
                                  await controller.updateLocationFromGps();
                              if (err != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err)),
                                );
                              }
                            },
                      icon: const Icon(Icons.my_location_rounded,
                          color: Colors.white, size: 16),
                      label: const Text('GPS',
                          style: TextStyle(color: Colors.white)),
                    ),
                    IconButton(
                      onPressed: () => _pickCity(context),
                      icon: const Icon(Icons.edit_location_alt_outlined,
                          color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (next != null) ...[
                  Text(
                    'الصلاة القادمة: ${next.type.nameAr}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  Text(
                    next.formatted12h(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'متبقي ${PrayerCalculator.formatRemaining(controller.timeUntilNextPrayer)}',
                    style: TextStyle(
                      color: p.hijriText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Today's Prayer Times
          ...controller.todayPrayers.map((entry) {
            final enabled =
                controller.enabledAdhanPrayers.contains(entry.type.id);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: entry.isNext ? p.primaryContainer : p.surface,
              child: ListTile(
                leading: Icon(
                  entry.type == PrayerType.sunrise
                      ? Icons.wb_sunny_outlined
                      : Icons.mosque_outlined,
                  color: entry.isNext ? p.onPrimaryContainer : p.primary,
                ),
                title: Text(
                  entry.type.nameAr,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: entry.isNext
                        ? p.onPrimaryContainer
                        : p.onBackground,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.formatted12h(),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: entry.isNext
                            ? p.onPrimaryContainer
                            : p.onBackground,
                      ),
                    ),
                    if (entry.type.isAdhanPrayer) ...[
                      const SizedBox(width: 6),
                      IconButton(
                        icon: Icon(
                          enabled
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_off_outlined,
                          color: enabled ? p.primary : p.onSurfaceVariant,
                        ),
                        onPressed: () =>
                            controller.toggleAdhanPrayer(entry.type.id),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),

          // Muezzin selector with preview
          Text(
            'صوت المؤذن (معاينة أوفلاين)',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: p.onBackground,
            ),
          ),
          const SizedBox(height: 8),
          ...famousSheikhs.map((sheikh) {
            final selected = sheikh.id == controller.selectedSheikhId;
            final playing = controller.audio.activeKind == 'adhan' &&
                controller.audio.activeId == sheikh.id &&
                controller.isAudioPlaying;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? p.primary : p.onSurfaceVariant,
                ),
                title: Text(sheikh.nameAr,
                    style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500)),
                subtitle: Text(sheikh.subtitleAr,
                    style: TextStyle(fontSize: 11.5, color: p.onSurfaceVariant)),
                trailing: IconButton(
                  icon: Icon(
                    playing
                        ? Icons.stop_circle_rounded
                        : Icons.play_circle_fill_rounded,
                    color: p.primary,
                    size: 30,
                  ),
                  onPressed: () => controller.previewAdhan(sheikh),
                ),
                onTap: () => controller.setSelectedSheikh(sheikh.id),
              ),
            );
          }),
          const SizedBox(height: 12),

          // iOS Notice
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 20, color: p.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ملاحظة لآيفون: يستخدم iOS الإشعارات المحلية لتنبيهات الأذان (بحد أقصى ٣٠ ثانية لصوت الإشعار عندما يكون التطبيق مغلقاً).',
                    style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
