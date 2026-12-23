import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';

class QuranRecitationMiniBar extends StatelessWidget {
  const QuranRecitationMiniBar({
    super.key,
    required this.controller,
    required this.onPickReciter,
  });

  final AppController controller;
  final VoidCallback onPickReciter;

  @override
  Widget build(BuildContext context) {
    final kind = controller.audio.activeKind;
    if (kind != 'surah' && kind != 'ayah') return const SizedBox.shrink();
    final p = controller.palette;
    final dur = controller.audioDuration.inMilliseconds;
    final pos = controller.audioPosition.inMilliseconds;
    final progress = dur > 0 ? (pos / dur).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: p.surface.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.primary.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.12),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.graphic_eq_rounded,
                    color: p.onPrimaryContainer, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.audio.activeLabel ?? 'جاري التلاوة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: p.onBackground,
                      ),
                    ),
                    Text(
                      controller.selectedOfflineReciter.nameAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: p.primary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onPickReciter,
                icon: Icon(Icons.person_outline_rounded, color: p.primary),
                tooltip: 'تغيير القارئ',
              ),
              if (controller.isAudioBuffering)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: p.primary,
                    ),
                  ),
                )
              else
                IconButton(
                  onPressed: () => controller.audio.togglePlayPause(),
                  icon: Icon(
                    controller.isAudioPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_filled_rounded,
                    color: p.primary,
                    size: 32,
                  ),
                ),
              IconButton(
                onPressed: () => controller.stopAudio(),
                icon: Icon(Icons.close_rounded, color: p.onSurfaceVariant),
                tooltip: 'إيقاف',
              ),
            ],
          ),
          if (dur > 0) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 3.5,
                backgroundColor: p.surfaceContainerHigh,
                color: p.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> showReciterPickerSheet(
  BuildContext context, {
  required AppController controller,
  required ValueChanged<OfflineReciter> onSelected,
}) {
  final p = controller.palette;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: p.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: ListenableBuilder(
          listenable: Listenable.merge([controller, controller.offlineRepo]),
          builder: (_, _) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اختر القارئ',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: p.onBackground,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: offlineReciters.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final rec = offlineReciters[idx];
                          final selected =
                              rec.id == controller.selectedOfflineReciterId;
                          final count =
                              controller.offlineRepo.countDownloadedFor(rec.id);
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              controller.setSelectedOfflineReciter(rec.id);
                              Navigator.pop(ctx);
                              onSelected(rec);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? p.primaryContainer
                                    : p.surfaceContainer,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? p.primary
                                      : p.outline.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rec.nameAr,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? p.onPrimaryContainer
                                                : p.onBackground,
                                          ),
                                        ),
                                        Text(
                                          rec.styleAr,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: p.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (count > 0)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: p.primary.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        '${toArabicDigits(count)} سورة أوفلاين',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: p.primary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
