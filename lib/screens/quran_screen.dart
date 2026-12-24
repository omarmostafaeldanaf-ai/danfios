import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/quran_models.dart';
import '../services/mushaf_page_cache_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ayah_detail_sheet.dart';
import '../widgets/mushaf_font_setup_screen.dart';
import '../widgets/quran_font_weight_selector.dart';
import '../widgets/quran_recitation_mini_bar.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({
    super.key,
    required this.controller,
    this.initialPage,
    this.onBackHome,
  });

  final AppController controller;
  final int? initialPage;
  final VoidCallback? onBackHome;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  static const double _exactMushafFontSizeSp = 21.0;

  late PageController _pageController;
  late int _currentPage;
  bool _showTopBar = true;

  @override
  void initState() {
    super.initState();
    _currentPage =
        (widget.initialPage ?? widget.controller.bookmark.page).clamp(1, 604);
    _pageController = PageController(initialPage: _currentPage - 1);
    _prefetchNeighbors(_currentPage);
  }

  @override
  void didUpdateWidget(covariant QuranScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPage != null &&
        widget.initialPage != oldWidget.initialPage) {
      _jumpToPage(widget.initialPage!);
    }
  }

  void _prefetchNeighbors(int page) {
    for (final p in [page, page + 1, page - 1]) {
      if (p >= 1 && p <= 604) {
        widget.controller.mushafCache.getOrLoadPage(p, allowNetwork: true);
      }
    }
  }

  void _jumpToPage(int page) {
    final target = page.clamp(1, 604);
    setState(() => _currentPage = target);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target - 1);
    }
    _prefetchNeighbors(target);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: Listenable.merge([c, c.mushafCache]),
      builder: (context, _) {
        final p = c.palette;
        final pageData = c.quranRepo.getPage(_currentPage) ??
            MushafPage(
              pageNumber: _currentPage,
              ayahs: const [],
              primarySurahName: '',
              primarySurahId: 1,
              juz: 1,
              hizbQuarter: 1,
            );
        final primarySurah = pageData.ayahs.isNotEmpty
            ? c.quranRepo.getSurah(pageData.primarySurahId)
            : null;
        final khatmah = c.khatmahPlan;
        final isInWird = khatmah.isActive &&
            !khatmah.isCompleted &&
            _currentPage >= khatmah.todayFromPage &&
            _currentPage <= khatmah.todayToPage;

        return Scaffold(
          backgroundColor: p.mushafPaper,
          body: SafeArea(
            child: Column(
              children: [
                if (_showTopBar)
                  _buildTopBar(context, c, p, pageData, primarySurah),
                if (isInWird) _buildActiveWirdBanner(c, p),
                if (!c.mushafCache.state.isComplete)
                  _buildIncompleteFontsBanner(context, c, p),
                Expanded(
                  child: Stack(
                    children: [
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: 604,
                          onPageChanged: (idx) {
                            final next = idx + 1;
                            setState(() => _currentPage = next);
                            _prefetchNeighbors(next);
                          },
                          itemBuilder: (_, idx) {
                            final pageNum = idx + 1;
                            final mp = c.quranRepo.getPage(pageNum) ??
                                MushafPage(
                                  pageNumber: pageNum,
                                  ayahs: const [],
                                  primarySurahName: '',
                                  primarySurahId: 1,
                                  juz: 1,
                                  hizbQuarter: 1,
                                );
                            final pageChild = c.quranReadMode == QuranReadMode.ayatList
                                ? _AyatListPageView(
                                    controller: c,
                                    page: mp,
                                    onTapAyah: (a) => showAyahDetailSheet(
                                        context,
                                        controller: c,
                                        ayah: a),
                                  )
                                : _MushafPageView(
                                    controller: c,
                                    page: mp,
                              exactFontSize: _exactMushafFontSizeSp,
                              onTapBody: () =>
                                  setState(() => _showTopBar = !_showTopBar),
                              onTapAyah: (a) => showAyahDetailSheet(context,
                                  controller: c, ayah: a),
                            );
                            return AnimatedBuilder(
                              animation: _pageController,
                              builder: (context, child) {
                                double value = 0;
                                if (_pageController.position.haveDimensions) {
                                  value = idx -
                                      (_pageController.page ?? idx.toDouble());
                                }
                                final clamped = value.clamp(-1.0, 1.0);
                                return Transform(
                                  alignment: clamped > 0
                                      ? Alignment.centerLeft
                                      : Alignment.centerRight,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, 0.001)
                                    ..rotateY(clamped * 0.45),
                                  child: Opacity(
                                    opacity: (1 - clamped.abs() * 0.25)
                                        .clamp(0.0, 1.0),
                                    child: child,
                                  ),
                                );
                              },
                              child: pageChild,
                            );
                          },
                        ),
                      ),
                      if (!_showTopBar)
                        Positioned(
                          bottom: 12,
                          left: 12,
                          child: IconButton.filledTonal(
                            onPressed: () => setState(() => _showTopBar = true),
                            icon: const Icon(Icons.visibility_rounded),
                            tooltip: 'إظهار الشريط',
                          ),
                        ),
                    ],
                  ),
                ),
                QuranRecitationMiniBar(
                  controller: c,
                  onPickReciter: () => showReciterPickerSheet(
                    context,
                    controller: c,
                    onSelected: (rec) {
                      if (primarySurah != null) {
                        c.playSurahAudio(primarySurah, rec);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    AppController c,
    AlDanafPalette p,
    MushafPage pageData,
    Surah? primarySurah,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(bottom: BorderSide(color: p.outline.withValues(alpha: 0.25))),
      ),
      child: Row(
        children: [
          if (widget.onBackHome != null)
            IconButton(
              onPressed: widget.onBackHome,
              icon: Icon(Icons.arrow_back_rounded, color: p.onBackground),
              tooltip: 'الرئيسية',
            ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _openSearchAndIndexSheet(context, c),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatSurahHeaderCornerName(pageData.primarySurahName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: p.primary,
                      ),
                    ),
                    Text(
                      '${formatJuzOrdinalAr(pageData.juz)} • ص ${toArabicDigits(_currentPage)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: p.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              if (pageData.ayahs.isNotEmpty) {
                c.playAyahQueue(pageData.ayahs, c.selectedOfflineReciter);
              } else if (primarySurah != null) {
                c.playSurahAudio(primarySurah, c.selectedOfflineReciter);
              }
            },
            icon: Icon(Icons.headphones_rounded, color: p.primary),
            tooltip: 'استماع للآيات',
          ),
          IconButton(
            onPressed: () => _openSearchAndIndexSheet(context, c),
            icon: Icon(Icons.search_rounded, color: p.onBackground),
            tooltip: 'الفهرس والبحث',
          ),
          IconButton(
            onPressed: () => _openSettingsSheet(context, c),
            icon: Icon(Icons.tune_rounded, color: p.onBackground),
            tooltip: 'إعدادات المصحف',
          ),
          IconButton(
            onPressed: () => setState(() => _showTopBar = false),
            icon: Icon(Icons.visibility_off_outlined, color: p.onSurfaceVariant),
            tooltip: 'إخفاء الشريط',
          ),
        ],
      ),
    );
  }

  Widget _buildActiveWirdBanner(AppController c, AlDanafPalette p) {
    final k = c.khatmahPlan;
    final doneToday = k.isTodayDone(c.todayKey);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: p.primaryContainer.withValues(alpha: 0.7),
      child: Row(
        children: [
          Icon(Icons.auto_stories_rounded, size: 16, color: p.onPrimaryContainer),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'ورد اليوم: ص ${toArabicDigits(k.todayFromPage)} إلى ${toArabicDigits(k.todayToPage)}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: p.onPrimaryContainer,
              ),
            ),
          ),
          if (!doneToday)
            TextButton(
              onPressed: () => c.completeTodayWird(),
              child: const Text('أتممت الورد'),
            )
          else
            Text(
              'تم الإنجاز ✓',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: p.primary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIncompleteFontsBanner(
      BuildContext context, AppController c, AlDanafPalette p) {
    final st = c.mushafCache.state;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MushafFontSetupScreen(
            cacheService: c.mushafCache,
            palette: p,
            autoStartOnOpen: false,
            onContinueToApp: () => Navigator.pop(context),
          ),
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        color: p.tertiary.withValues(alpha: 0.14),
        child: Row(
          children: [
            Icon(Icons.download_for_offline_outlined,
                size: 16, color: p.tertiary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'خطوط مصحف المدينة (${toArabicDigits(st.downloadedCount)}/${toArabicDigits(st.totalCount)}) — اضغط للاستكمال أوفلاين',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: p.onBackground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSettingsSheet(BuildContext context, AppController c) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: ListenableBuilder(
          listenable: c,
          builder: (_, _) {
            final p = c.palette;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إعدادات القراءة',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: p.onBackground,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: QuranReadMode.values.map((m) {
                        final sel = c.quranReadMode == m;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Center(child: Text(m.labelAr)),
                              selected: sel,
                              onSelected: (_) => c.setQuranReadMode(m),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('حجم الخط: ${toArabicDigits(c.quranFontSize.round())}',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.onBackground)),
                        TextButton(
                          onPressed: () {
                            c.setQuranReadMode(QuranReadMode.mushaf);
                            c.setQuranFontSize(_exactMushafFontSizeSp);
                          },
                          child: const Text('إرجاع المصحف ١٥ سطراً'),
                        ),
                      ],
                    ),
                    Slider(
                      value: c.quranFontSize,
                      min: 16,
                      max: 34,
                      divisions: 18,
                      onChanged: (v) => c.setQuranFontSize(v),
                    ),
                    const SizedBox(height: 8),
                    Text('وزن الخط:',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: p.onBackground)),
                    const SizedBox(height: 8),
                    QuranFontWeightSelector(
                      selectedWeight: c.quranFontWeight,
                      onSelectWeight: (w) => c.setQuranFontWeight(w),
                      palette: p,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openSearchAndIndexSheet(BuildContext context, AppController c) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => _QuranSearchAndIndexSheet(
        controller: c,
        onSelectPage: (page) {
          Navigator.pop(ctx);
          _jumpToPage(page);
        },
      ),
    );
  }
}

class _MushafPageView extends StatefulWidget {
  const _MushafPageView({
    required this.controller,
    required this.page,
    required this.exactFontSize,
    required this.onTapBody,
    required this.onTapAyah,
  });

  final AppController controller;
  final MushafPage page;
  final double exactFontSize;
  final VoidCallback onTapBody;
  final ValueChanged<Ayah> onTapAyah;

  @override
  State<_MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<_MushafPageView> {
  QcfPageData? _qcf;

  @override
  void initState() {
    super.initState();
    _loadQcf();
  }

  @override
  void didUpdateWidget(covariant _MushafPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page.pageNumber != widget.page.pageNumber) {
      _loadQcf();
    }
  }

  Future<void> _loadQcf() async {
    final cached = widget.controller.mushafCache.getCachedPage(widget.page.pageNumber);
    if (cached != null && cached.fontLoaded) {
      if (mounted) setState(() => _qcf = cached);
      return;
    }
    final loaded = await widget.controller.mushafCache
        .getOrLoadPage(widget.page.pageNumber, allowNetwork: true);
    if (mounted) setState(() => _qcf = loaded);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final qcf = _qcf;
    final isZoomed = c.quranFontSize > widget.exactFontSize + 0.5;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: widget.onTapBody,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
        color: p.mushafPaper,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatJuzOrdinalAr(widget.page.juz),
                  style: TextStyle(fontSize: 11, color: p.onSurfaceVariant),
                ),
                Text(
                  formatSurahHeaderCornerName(widget.page.primarySurahName),
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: p.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Expanded(
              child: qcf != null && qcf.fontLoaded
                  ? (isZoomed
                      ? _buildZoomedQcfBody(c, p, qcf)
                      : _buildExact15LineQcfBody(c, p, qcf))
                  : _buildUthmanicFallbackBody(c, p),
            ),
            const SizedBox(height: 4),
            _WahyPageNumberOrnament(
              pageNumber: widget.page.pageNumber,
              hizbQuarter: widget.page.hizbQuarter,
              palette: p,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExact15LineQcfBody(
      AppController c, AlDanafPalette p, QcfPageData qcf) {
    final headersByLine = <int, List<QcfSurahHeader>>{};
    for (final h in qcf.surahHeaders) {
      headersByLine.putIfAbsent(h.headerLine, () => []).add(h);
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (var line = 0; line <= 15; line++) ...[
          if (headersByLine.containsKey(line))
            for (final h in headersByLine[line]!)
              _SurahBannerCartouche(surahId: h.surahId, palette: p),
          for (final h in qcf.surahHeaders)
            if (h.basmalahLine == line && h.surahId != 1 && h.surahId != 9)
              _QcfBasmalahRow(palette: p),
          if (line >= 1 && (qcf.lines[line]?.isNotEmpty ?? false))
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  textDirection: TextDirection.rtl,
                  children: qcf.lines[line]!.map((w) {
                    final ayah = _findAyah(w.surahId, w.ayahNumber);
                    final isPlayingAyah = ayah != null &&
                        c.audio.activeKind == 'ayah' &&
                        c.audio.activeId ==
                            '${c.selectedOfflineReciterId}:${ayah.globalNumber}' &&
                        c.isAudioPlaying;
                    final isBookmarked = ayah != null &&
                        (c.multiBookmarks.reading.surahId == ayah.surahId &&
                                c.multiBookmarks.reading.ayahNumberInSurah ==
                                    ayah.numberInSurah ||
                            (c.multiBookmarks.wird?.surahId == ayah.surahId &&
                                c.multiBookmarks.wird?.ayahNumberInSurah ==
                                    ayah.numberInSurah) ||
                            (c.multiBookmarks.memorization?.surahId ==
                                    ayah.surahId &&
                                c.multiBookmarks.memorization
                                        ?.ayahNumberInSurah ==
                                    ayah.numberInSurah));
                    return GestureDetector(
                      onTap: () {
                        if (ayah != null) widget.onTapAyah(ayah);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isPlayingAyah
                              ? p.tertiary.withValues(alpha: 0.28)
                              : (isBookmarked
                                  ? p.mushafHighlight
                                  : Colors.transparent),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          w.codeV2,
                          style: TextStyle(
                            fontFamily: qcf.fontFamily,
                            fontSize: c.quranFontSize,
                            fontWeight: c.quranFontWeight.fontWeight,
                            color: w.isVerseEnd ? p.tertiary : p.onBackground,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildZoomedQcfBody(
      AppController c, AlDanafPalette p, QcfPageData qcf) {
    final headersByLine = <int, List<QcfSurahHeader>>{};
    for (final h in qcf.surahHeaders) {
      headersByLine.putIfAbsent(h.headerLine, () => []).add(h);
    }

    final segments = <Widget>[];
    var currentWords = <QcfWord>[];

    void flushWords() {
      if (currentWords.isEmpty) return;
      final wordsToRender = List<QcfWord>.from(currentWords);
      currentWords.clear();
      segments.add(
        Wrap(
          alignment: WrapAlignment.start,
          textDirection: TextDirection.rtl,
          children: wordsToRender.map((w) {
            final ayah = _findAyah(w.surahId, w.ayahNumber);
            final isPlayingAyah = ayah != null &&
                c.audio.activeKind == 'ayah' &&
                c.audio.activeId ==
                    '${c.selectedOfflineReciterId}:${ayah.globalNumber}' &&
                c.isAudioPlaying;
            final isBookmarked = ayah != null &&
                (c.multiBookmarks.reading.surahId == ayah.surahId &&
                        c.multiBookmarks.reading.ayahNumberInSurah ==
                            ayah.numberInSurah ||
                    (c.multiBookmarks.wird?.surahId == ayah.surahId &&
                        c.multiBookmarks.wird?.ayahNumberInSurah ==
                            ayah.numberInSurah) ||
                    (c.multiBookmarks.memorization?.surahId == ayah.surahId &&
                        c.multiBookmarks.memorization?.ayahNumberInSurah ==
                            ayah.numberInSurah));
            return GestureDetector(
              onTap: () {
                if (ayah != null) widget.onTapAyah(ayah);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isPlayingAyah
                      ? p.tertiary.withValues(alpha: 0.28)
                      : (isBookmarked
                          ? p.mushafHighlight
                          : Colors.transparent),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${w.codeV2} ',
                  style: TextStyle(
                    fontFamily: qcf.fontFamily,
                    fontSize: c.quranFontSize,
                    fontWeight: c.quranFontWeight.fontWeight,
                    color: w.isVerseEnd ? p.tertiary : p.onBackground,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }

    for (var line = 0; line <= 15; line++) {
      if (headersByLine.containsKey(line)) {
        flushWords();
        for (final h in headersByLine[line]!) {
          segments.add(_SurahBannerCartouche(surahId: h.surahId, palette: p));
          if (h.surahId != 1 && h.surahId != 9) {
            segments.add(_QcfBasmalahRow(palette: p));
          }
        }
      }
      if (line >= 1 && (qcf.lines[line]?.isNotEmpty ?? false)) {
        currentWords.addAll(qcf.lines[line]!);
      }
    }
    flushWords();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: segments,
      ),
    );
  }

  Widget _buildUthmanicFallbackBody(AppController c, AlDanafPalette p) {
    return SingleChildScrollView(
      child: Column(
        children: widget.page.ayahs.map((a) {
          return Column(
            children: [
              if (a.numberInSurah == 1) ...[
                _SurahBannerCartouche(surahId: a.surahId, palette: p),
                if (a.showBasmalahBefore) _QcfBasmalahRow(palette: p),
              ],
              InkWell(
                onTap: () => widget.onTapAyah(a),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '${a.text} ﴿${toArabicDigits(a.numberInSurah)}﴾',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'UthmanicHafs',
                      fontSize: c.quranFontSize,
                      fontWeight: c.quranFontWeight.fontWeight,
                      height: 1.9,
                      color: p.onBackground,
                    ),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Ayah? _findAyah(int surahId, int ayahNum) {
    for (final a in widget.page.ayahs) {
      if (a.surahId == surahId && a.numberInSurah == ayahNum) return a;
    }
    return null;
  }
}

class _SurahBannerCartouche extends StatelessWidget {
  const _SurahBannerCartouche({
    required this.surahId,
    required this.palette,
    this.surahName,
  });
  final int surahId;
  final AlDanafPalette palette;
  final String? surahName;

  @override
  Widget build(BuildContext context) {
    final raw = (surahName ?? '').replaceFirst('سورة ', '').trim();
    final asset = palette.isDark
        ? 'assets/images/bg_surah_banner_dark.svg'
        : 'assets/images/bg_surah_banner_light.svg';
    return AspectRatio(
      aspectRatio: 8.727,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(asset, fit: BoxFit.fill, width: double.infinity),
          if (raw.isNotEmpty)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                raw,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: palette.onBackground,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QcfBasmalahRow extends StatelessWidget {
  const _QcfBasmalahRow({required this.palette});
  final AlDanafPalette palette;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: 'QCF_P1',
      fontSize: 21,
      color: palette.onBackground,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        textDirection: TextDirection.rtl,
        children: [
          Text('\uFC41', style: style),
          const SizedBox(width: 2.5),
          Text('\uFC42', style: style),
          const SizedBox(width: 1),
          Text('\uFC43\uFC44', style: style),
        ],
      ),
    );
  }
}

class _WahyPageNumberOrnament extends StatelessWidget {
  const _WahyPageNumberOrnament({
    required this.pageNumber,
    required this.hizbQuarter,
    required this.palette,
  });

  final int pageNumber;
  final int hizbQuarter;
  final AlDanafPalette palette;

  @override
  Widget build(BuildContext context) {
    final asset = palette.isDark
        ? 'assets/images/bg_page_number_ornament_dark.svg'
        : 'assets/images/bg_page_number_ornament_light.svg';
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            formatHizbRub(hizbQuarter),
            style: TextStyle(fontSize: 11, color: palette.onSurfaceVariant),
          ),
        ),
        SizedBox(
          width: 96,
          height: 32,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SvgPicture.asset(asset, fit: BoxFit.contain),
              Text(
                toArabicDigits(pageNumber),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: palette.onBackground,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AyatListPageView extends StatelessWidget {
  const _AyatListPageView({
    required this.controller,
    required this.page,
    required this.onTapAyah,
  });

  final AppController controller;
  final MushafPage page;
  final ValueChanged<Ayah> onTapAyah;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    return FutureBuilder<QcfPageData?>(
      future: controller.mushafCache
          .getOrLoadPage(page.pageNumber, allowNetwork: true),
      initialData: controller.mushafCache.getCachedPage(page.pageNumber),
      builder: (context, snapshot) {
        final qcf = snapshot.data;
        final useQcf = qcf != null && qcf.fontLoaded;
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: page.ayahs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, idx) {
            final a = page.ayahs[idx];
            final isBookmarked = controller.bookmark.surahId == a.surahId &&
                controller.bookmark.ayahNumberInSurah == a.numberInSurah;
            final qcfWords = <QcfWord>[];
            if (useQcf) {
              for (final words in qcf.lines.values) {
                for (final w in words) {
                  if (w.surahId == a.surahId &&
                      w.ayahNumber == a.numberInSurah) {
                    qcfWords.add(w);
                  }
                }
              }
            }
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onTapAyah(a),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isBookmarked ? p.mushafHighlight : p.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isBookmarked
                        ? p.primary
                        : p.outline.withValues(alpha: 0.28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (a.numberInSurah == 1) ...[
                      _SurahBannerCartouche(
                        surahId: a.surahId,
                        surahName: a.surahName,
                        palette: p,
                      ),
                      if (a.showBasmalahBefore) _QcfBasmalahRow(palette: p),
                      const SizedBox(height: 6),
                    ],
                    if (qcfWords.isNotEmpty)
                      Text.rich(
                        TextSpan(
                          children: qcfWords
                              .map(
                                (w) => TextSpan(
                                  text: w.codeV2,
                                  style: TextStyle(
                                    fontFamily: qcf!.fontFamily,
                                    fontSize: controller.quranFontSize,
                                    fontWeight:
                                        controller.quranFontWeight.fontWeight,
                                    height: 1.9,
                                    color: w.isVerseEnd
                                        ? p.primary
                                        : p.onBackground,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                      )
                    else
                      Text(
                        '${a.text} ﴿${toArabicDigits(a.numberInSurah)}﴾',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontFamily: 'AmiriQuran',
                          fontSize: controller.quranFontSize,
                          fontWeight: controller.quranFontWeight.fontWeight,
                          height: 1.9,
                          color: p.onBackground,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _QuranSearchAndIndexSheet extends StatefulWidget {
  const _QuranSearchAndIndexSheet({
    required this.controller,
    required this.onSelectPage,
  });

  final AppController controller;
  final ValueChanged<int> onSelectPage;

  @override
  State<_QuranSearchAndIndexSheet> createState() =>
      _QuranSearchAndIndexSheetState();
}

class _QuranSearchAndIndexSheetState extends State<_QuranSearchAndIndexSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final surahs = c.quranRepo.surahs;
    final juzs = c.quranRepo.juzList;
    final ayahHits = _query.trim().length >= 2
        ? c.quranRepo.search(_query).ayahs
        : const <Ayah>[];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 4,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          builder: (_, _) => Column(
            children: [
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'ابحث في الآيات أو السور...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: p.surfaceContainer,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const TabBar(
                tabs: [
                  Tab(text: 'السور'),
                  Tab(text: 'الأجزاء'),
                  Tab(text: 'الآيات'),
                  Tab(text: 'العلامات'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    ListView.builder(
                      itemCount: surahs.length,
                      itemBuilder: (_, idx) {
                        final s = surahs[idx];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: p.primaryContainer,
                            child: Text(toArabicDigits(s.id),
                                style: TextStyle(
                                    color: p.onPrimaryContainer, fontSize: 12)),
                          ),
                          title: Text(s.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                              '${s.revelationTypeAr} • ${toArabicDigits(s.ayahs.length)} آية'),
                          trailing: Text('ص ${toArabicDigits(s.startPage)}',
                              style: TextStyle(color: p.primary)),
                          onTap: () => widget.onSelectPage(s.startPage),
                        );
                      },
                    ),
                    ListView.builder(
                      itemCount: juzs.length,
                      itemBuilder: (_, idx) {
                        final j = juzs[idx];
                        return ListTile(
                          title: Text(
                              '${formatJuzOrdinalAr(j.number)} — ${j.nameAr}'),
                          subtitle: Text(
                              '${j.startSurahName} • آية ${toArabicDigits(j.startAyahNumber)}'),
                          trailing: Text('ص ${toArabicDigits(j.startPage)}',
                              style: TextStyle(color: p.primary)),
                          onTap: () => widget.onSelectPage(j.startPage),
                        );
                      },
                    ),
                    ayahHits.isEmpty
                        ? Center(
                            child: Text(
                              _query.trim().length < 2
                                  ? 'اكتب كلمتين أو أكثر للبحث في القرآن الكريم'
                                  : 'لا توجد نتائج مطابقة',
                              style: TextStyle(color: p.onSurfaceVariant),
                            ),
                          )
                        : ListView.builder(
                            itemCount: ayahHits.length,
                            itemBuilder: (_, idx) {
                              final a = ayahHits[idx];
                              return ListTile(
                                title: Text(a.text,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                                subtitle: Text(
                                    '${a.surahName} • آية ${toArabicDigits(a.numberInSurah)}'),
                                trailing: Text('ص ${toArabicDigits(a.page)}'),
                                onTap: () => widget.onSelectPage(a.page),
                              );
                            },
                          ),
                    ListView(
                      padding: const EdgeInsets.all(14),
                      children: BookmarkSlot.values.map((slot) {
                        final bm = c.multiBookmarks.get(slot);
                        return Card(
                          child: ListTile(
                            title: Text(slot.labelAr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(bm == null
                                ? 'غير محفوظة بعد'
                                : '${bm.surahName} • آية ${toArabicDigits(bm.ayahNumberInSurah)} • ص ${toArabicDigits(bm.page)}'),
                            trailing: bm != null
                                ? const Icon(Icons.arrow_forward_ios_rounded,
                                    size: 16)
                                : null,
                            onTap: bm != null
                                ? () => widget.onSelectPage(bm.page)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
