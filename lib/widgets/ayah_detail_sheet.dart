import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import 'islamic_ornaments.dart';
import 'quran_recitation_mini_bar.dart';
import 'share_card_sheet.dart';

Future<void> showAyahDetailSheet(
  BuildContext context, {
  required AppController controller,
  required Ayah ayah,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: controller.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _AyahDetailSheet(controller: controller, ayah: ayah),
  );
}

class _AyahDetailSheet extends StatefulWidget {
  const _AyahDetailSheet({required this.controller, required this.ayah});
  final AppController controller;
  final Ayah ayah;

  @override
  State<_AyahDetailSheet> createState() => _AyahDetailSheetState();
}

class _AyahDetailSheetState extends State<_AyahDetailSheet> {
  TafsirBook _book = TafsirBook.muyassar;
  String? _tafsirText;
  bool _loadingTafsir = true;

  @override
  void initState() {
    super.initState();
    _loadTafsir();
  }

  Future<void> _loadTafsir() async {
    setState(() => _loadingTafsir = true);
    final res = await widget.controller.tafsirRepo.getAyahTafsir(
      book: _book,
      surahId: widget.ayah.surahId,
      ayahNumber: widget.ayah.numberInSurah,
    );
    if (!mounted) return;
    setState(() {
      _tafsirText = res;
      _loadingTafsir = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final ayah = widget.ayah;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final isThisPlaying = c.audio.activeKind == 'ayah' &&
              c.audio.activeId?.endsWith(':${ayah.globalNumber}') == true &&
              c.isAudioPlaying;

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            minChildSize: 0.45,
            maxChildSize: 0.94,
            builder: (_, scrollCtrl) => ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.outline.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${ayah.surahName} • آية ${toArabicDigits(ayah.numberInSurah)}',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: p.primary,
                            ),
                          ),
                          Text(
                            'صفحة ${toArabicDigits(ayah.page)} • ${formatJuzOrdinalAr(ayah.juz)} • ${formatHizbRub(ayah.hizbQuarter)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: p.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(
                            text:
                                '${ayah.text} (${ayah.surahName}: ${toArabicDigits(ayah.numberInSurah)})'));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ الآية الكريمة')),
                        );
                      },
                      icon: Icon(Icons.copy_rounded, color: p.primary),
                      tooltip: 'نسخ',
                    ),
                    IconButton(
                      onPressed: () {
                        showShareCardPreviewSheet(
                          context,
                          palette: p,
                          payload: ShareCardPayload.ayah(
                            titleAr: 'آية كريمة',
                            mainTextAr: ayah.text,
                            footerPrimaryAr:
                                '${ayah.surahName} • آية ${toArabicDigits(ayah.numberInSurah)}',
                            footerSecondaryAr:
                                'صفحة ${toArabicDigits(ayah.page)} • ${formatJuzOrdinalAr(ayah.juz)}',
                            noteTitleAr: 'تفسير ${_book.titleAr}',
                            noteTextAr: _tafsirText,
                          ),
                        );
                      },
                      icon: Icon(Icons.share_rounded, color: p.primary),
                      tooltip: 'بطاقة مشاركة',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.mushafPaper,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.mushafFrame.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    ayah.text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: 22,
                      height: 1.9,
                      color: p.onBackground,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: PillButton(
                        text: isThisPlaying ? 'إيقاف التلاوة' : 'استماع للآية',
                        icon: isThisPlaying
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        onClick: () {
                          if (isThisPlaying) {
                            c.stopAudio();
                          } else {
                            c.playAyahAudio(ayah, c.selectedOfflineReciter);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedPillButton(
                      text: c.selectedOfflineReciter.nameAr.split(' ').first,
                      icon: Icons.person_outline_rounded,
                      onClick: () => showReciterPickerSheet(
                        context,
                        controller: c,
                        onSelected: (rec) => c.playAyahAudio(ayah, rec),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'حفظ العلامة في:',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: p.onBackground,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: BookmarkSlot.values.map((slot) {
                    final current = c.multiBookmarks.get(slot);
                    final isHere = current?.surahId == ayah.surahId &&
                        current?.ayahNumberInSurah == ayah.numberInSurah;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            await c.saveBookmark(ayah, slot: slot);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content:
                                        Text('تم حفظ ${slot.labelAr} عند هذه الآية')),
                              );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isHere
                                  ? p.primary
                                  : p.surfaceContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              slot.shortLabelAr,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isHere ? p.onPrimary : p.onBackground,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  'التفسير',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: p.onBackground,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: TafsirBook.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final b = TafsirBook.values[idx];
                      final sel = b == _book;
                      return ChoiceChip(
                        label: Text(b.titleAr),
                        selected: sel,
                        onSelected: (_) {
                          setState(() => _book = b);
                          _loadTafsir();
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _loadingTafsir
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: CircularProgressIndicator(color: p.primary),
                          ),
                        )
                      : Text(
                          _tafsirText ??
                              'تعذر تحميل التفسير حالياً. تأكد من اتصالك بالإنترنت وحاول مرة أخرى.',
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.7,
                            color: p.onBackground,
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
