import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../models/quran_models.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final bearing = PrayerCalculator.calculateQiblaBearing(
      controller.latitude,
      controller.longitude,
    );
    final distanceKm = PrayerCalculator.distanceToKaabaKm(
      controller.latitude,
      controller.longitude,
    );

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(title: const Text('اتجاه القبلة')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.outline.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text('زاوية القبلة',
                          style: TextStyle(
                              fontSize: 12, color: p.onSurfaceVariant)),
                      Text(
                        '${toArabicDigits(bearing.round())}°',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: p.primary),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text('المسافة للكعبة',
                          style: TextStyle(
                              fontSize: 12, color: p.onSurfaceVariant)),
                      Text(
                        '${toArabicDigits(distanceKm)} كم',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: p.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            StreamBuilder<CompassEvent>(
              stream: FlutterCompass.events,
              builder: (context, snapshot) {
                final heading = snapshot.data?.heading;
                final angleDeg =
                    heading == null ? bearing : (bearing - heading);
                final aligned =
                    heading != null && (angleDeg.abs() % 360 < 5 || angleDeg.abs() % 360 > 355);

                return Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.surface,
                        border: Border.all(
                          color: aligned ? Colors.green : p.primary,
                          width: aligned ? 6 : 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (aligned ? Colors.green : p.primary)
                                .withValues(alpha: 0.2),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: Transform.rotate(
                        angle: angleDeg * math.pi / 180,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: 22,
                              child: Icon(
                                Icons.navigation_rounded,
                                size: 68,
                                color: aligned ? Colors.green : p.primary,
                              ),
                            ),
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: aligned
                                    ? Colors.green.withValues(alpha: 0.15)
                                    : p.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.mosque_rounded,
                                size: 28,
                                color: aligned
                                    ? Colors.green
                                    : p.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      heading == null
                          ? 'وجّه الهاتف أفقياً • قد لا يتوفر حساس البوصلة على المحاكي'
                          : (aligned
                              ? 'أنت الآن باتجاه القبلة المشرفة ✓'
                              : 'أدر الهاتف حتى يصبح السهم للأعلى'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: aligned ? Colors.green : p.onBackground,
                      ),
                    ),
                  ],
                );
              },
            ),
            const Spacer(),
            Text(
              controller.cityName,
              style: TextStyle(color: p.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
