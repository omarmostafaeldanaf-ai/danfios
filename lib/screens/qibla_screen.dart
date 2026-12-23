import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../models/quran_models.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../widgets/islamic_ornaments.dart';

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.palette;
        final bearing =
            PrayerCalculator.calculateQiblaBearing(c.latitude, c.longitude);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: p.background,
            appBar: AppBar(title: const Text('اتجاه القبلة')),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(
                    child: StreamBuilder<CompassEvent>(
                      stream: FlutterCompass.events,
                      builder: (context, snap) {
                        final heading = snap.data?.heading ?? 0.0;
                        final diff = ((bearing - heading + 540) % 360) - 180;
                        final aligned = diff.abs() <= 4.0;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: aligned
                                    ? p.primary
                                    : p.surfaceContainer,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                aligned
                                    ? 'أنت الآن باتجاه القبلة تماماً'
                                    : 'زاوية القبلة: ${toArabicDigits(bearing.round())}°',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: aligned
                                      ? p.onPrimary
                                      : p.onBackground,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Transform.rotate(
                              angle: ((bearing - heading) * math.pi / 180),
                              child: Container(
                                width: 230,
                                height: 230,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: p.surface,
                                  border: Border.all(
                                    color: aligned ? p.primary : p.tertiary,
                                    width: 4,
                                  ),
                                ),
                                child: Icon(
                                  Icons.navigation_rounded,
                                  size: 96,
                                  color: aligned ? p.primary : p.tertiary,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text('الموقع الحالي: ${c.cityName}'),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: PillButton(
                              text: c.isLocating
                                  ? 'جاري التحديد...'
                                  : 'تحديث الموقع عبر GPS',
                              icon: Icons.my_location_rounded,
                              enabled: !c.isLocating,
                              onClick: () => c.updateLocationFromGps(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
