import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import '../widgets/islamic_ornaments.dart';

class OfflineDownloadsScreen extends StatefulWidget {
  const OfflineDownloadsScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<OfflineDownloadsScreen> createState() => _OfflineDownloadsScreenState();
}

class _OfflineDownloadsScreenState extends State<OfflineDownloadsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: Listenable.merge([c, c.offlineRepo]),
      builder: (context, _) {
        final p = c.palette;
        final reciter = c.selectedOfflineReciter;
        final downloadedCount = c.offlineRepo.countDownloadedFor(reciter.id);
        final surahs = c.quranRepo.surahs.where((s) {
          if (_search.trim().isEmpty) return true;
          return normalizeArabicForSearch(s.name)
              .contains(normalizeArabicForSearch(_search.trim()));
        }).toList();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: p.background,
            appBar: AppBar(title: const Text('التلاوات بدون إنترنت')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'المساحة المستخدمة: ${c.offlineRepo.totalDownloadedMb.toStringAsFixed(1)} MB',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            if (downloadedCount > 0)
                              TextButton(
                                onPressed: () =>
                                    c.offlineRepo.deleteAllForReciter(reciter.id),
                                child: const Text('حذف الكل'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: offlineReciters.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, idx) {
                              final r = offlineReciters[idx];
                              final cnt =
                                  c.offlineRepo.countDownloadedFor(r.id);
                              return ChoiceChip(
                                label: Text(
                                    '${r.nameAr} (${toArabicDigits(cnt)})'),
                                selected: r.id == reciter.id,
                                onSelected: (_) =>
                                    c.setSelectedOfflineReciter(r.id),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (c.offlineRepo.isBatchRunning &&
                            c.offlineRepo.batchReciterId == reciter.id) ...[
                          LinearProgressIndicator(
                            value: c.offlineRepo.batchDone / 114,
                            color: p.primary,
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedPillButton(
                              text:
                                  'إيقاف التحميل (${toArabicDigits(c.offlineRepo.batchDone)}/١١٤)',
                              onClick: () => c.offlineRepo.cancelBatch(),
                            ),
                          ),
                        ] else
                          SizedBox(
                            width: double.infinity,
                            child: PillButton(
                              text:
                                  'تحميل المصحف كاملاً (${toArabicDigits(downloadedCount)}/١١٤)',
                              icon: Icons.download_rounded,
                              onClick: () =>
                                  c.offlineRepo.downloadFullMushaf(reciter),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن سورة...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: p.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                for (final s in surahs)
                  Builder(builder: (_) {
                    final st = c.offlineRepo.statusFor(reciter.id, s.id);
                    final isPlaying = c.audio.activeKind == 'surah' &&
                        c.audio.activeId == '${reciter.id}:${s.id}' &&
                        c.isAudioPlaying;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(s.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: st.isDownloading
                            ? LinearProgressIndicator(value: st.progress)
                            : Text(st.isDownloaded
                                ? 'محملة (${(st.fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB)'
                                : '${s.revelationTypeAr} • ${toArabicDigits(s.ayahs.length)} آية'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                if (isPlaying) {
                                  c.stopAudio();
                                } else {
                                  c.playSurahAudio(s, reciter);
                                }
                              },
                              icon: Icon(
                                isPlaying
                                    ? Icons.stop_circle_rounded
                                    : Icons.play_circle_fill_rounded,
                                color: p.primary,
                              ),
                            ),
                            if (st.isDownloaded)
                              IconButton(
                                onPressed: () =>
                                    c.offlineRepo.deleteSurah(reciter.id, s.id),
                                icon: const Icon(Icons.delete_outline_rounded),
                              )
                            else if (!st.isDownloading)
                              IconButton(
                                onPressed: () =>
                                    c.offlineRepo.downloadSurah(reciter, s.id),
                                icon: const Icon(Icons.download_rounded),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}
