import 'package:flutter/material.dart';
import '../models/adhkar_models.dart';
import '../state/app_controller.dart';

class DhikrReminderScreen extends StatelessWidget {
  const DhikrReminderScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(title: const Text('أصوات وتذكير الذكر')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (_, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'استمع لمقاطع الذكر المدمجة (تعمل بدون إنترنت على الآيفون والأندرويد).',
                style: TextStyle(fontSize: 13, color: p.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 14),
            ...dhikrAudioSamples.map((sample) {
              final playing = controller.audio.activeKind == 'dhikr' &&
                  controller.audio.activeId == sample.id &&
                  controller.isAudioPlaying;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                color: playing ? p.primaryContainer : p.surface,
                child: ListTile(
                  leading: Icon(
                    Icons.volume_up_rounded,
                    color: playing ? p.onPrimaryContainer : p.primary,
                  ),
                  title: Text(sample.titleAr,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(sample.subtitleAr,
                      style: TextStyle(fontSize: 12, color: p.onSurfaceVariant)),
                  trailing: IconButton(
                    icon: Icon(
                      playing
                          ? Icons.stop_circle_rounded
                          : Icons.play_circle_fill_rounded,
                      size: 32,
                      color: playing ? p.onPrimaryContainer : p.primary,
                    ),
                    onPressed: () => controller.playDhikrSample(sample),
                  ),
                  onTap: () => controller.playDhikrSample(sample),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
