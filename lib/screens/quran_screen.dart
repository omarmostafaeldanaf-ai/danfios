import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/quran_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({
    super.key,
    required this.controller,
    this.initialPage,
  });

  final AppController controller;
  final int? initialPage;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  late PageController _pageController;
  late int _currentPage;
  bool _showReader = true;
  int _indexTab = 0; // 0 = Surahs, 1 = Juz
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _currentPage =
        (widget.initialPage ?? widget.controller.bookmark.page).clamp(1, 604);
    _pageController = PageController(initialPage: _currentPage - 1);
  }

  @override
  void didUpdateWidget(covariant QuranScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPage != null &&
        widget.initialPage != oldWidget.initialPage) {
      _jumpToPage(widget.initialPage!);
    }
  }

  void _jumpToPage(int page) {
    final target = page.clamp(1, 604);
    setState(() {
      _currentPage = target;
      _showReader = true;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target - 1);
    } else {
      _pageController = PageController(initialPage: target - 1);
    }
  }

  void _showAyahSheet(Ayah ayah) {
    final p = widget.controller.palette;
    showModalBottomSheet(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${ayah.surahName} • آية ${toArabicDigits(ayah.numberInSurah)}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: p.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                ayah.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: 21,
                  height: 1.9,
                  color: p.onBackground,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        widget.controller.saveBookmark(ayah);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم حفظ علامة التلاوة')),
                        );
                      },
                      icon: const Icon(Icons.bookmark_add_rounded),
                      label: const Text('حفظ علامة'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Share.share(
                          '${ayah.text}\n\n[${ayah.surahName}: ${toArabicDigits(ayah.numberInSurah)}] — تطبيق الدنف',
                        );
                      },
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('مشاركة الآية'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFontSheet() {
    final p = widget.controller.palette;
    showModalBottomSheet(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ListenableBuilder(
        listenable: widget.controller,
        builder: (_, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إعدادات العرض والخط',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.onBackground,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<QuranReadMode>(
                  segments: const [
                    ButtonSegment(
                      value: QuranReadMode.mushaf,
                      label: Text('مود المصحف'),
                      icon: Icon(Icons.auto_stories_rounded),
                    ),
                    ButtonSegment(
                      value: QuranReadMode.ayatList,
                      label: Text('مود الآيات'),
                      icon: Icon(Icons.view_agenda_rounded),
                    ),
                  ],
                  selected: {widget.controller.quranReadMode},
                  onSelectionChanged: (s) =>
                      widget.controller.setQuranReadMode(s.first),
                ),
                const SizedBox(height: 16),
                Text(
                  'حجم الخط: ${toArabicDigits(widget.controller.quranFontSize.round())}',
                  style: TextStyle(color: p.onSurfaceVariant),
                ),
                Slider(
                  value: widget.controller.quranFontSize,
                  min: 17,
                  max: 34,
                  divisions: 17,
                  onChanged: (v) => widget.controller.setQuranFontSize(v),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final repo = widget.controller.quranRepo;
    final currentMushaf = repo.getPage(_currentPage);

    return Scaffold(
      backgroundColor: _showReader ? p.mushafPaper : p.background,
      appBar: AppBar(
        backgroundColor: _showReader ? p.mushafPaper : p.background,
        title: _showReader && currentMushaf != null
            ? Column(
                children: [
                  Text(
                    currentMushaf.primarySurahName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'ص ${toArabicDigits(_currentPage)} • الجزء ${toArabicDigits(currentMushaf.juz)} • ${formatHizbRub(currentMushaf.hizbQuarter)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: p.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            : const Text('القرآن الكريم'),
        leading: IconButton(
          tooltip: _showReader ? 'الفهرس والبحث' : 'العودة للمصحف',
          icon: Icon(_showReader ? Icons.list_alt_rounded : Icons.menu_book_rounded),
          onPressed: () => setState(() => _showReader = !_showReader),
        ),
        actions: [
          if (_showReader)
            IconButton(
              tooltip: 'الخط ونمط العرض',
              icon: const Icon(Icons.text_fields_rounded),
              onPressed: _showFontSheet,
            ),
        ],
      ),
      body: !repo.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : _showReader
              ? PageView.builder(
                  controller: _pageController,
                  itemCount: 604,
                  onPageChanged: (idx) => setState(() => _currentPage = idx + 1),
                  itemBuilder: (context, idx) {
                    final page = repo.getPage(idx + 1);
                    if (page == null) return const SizedBox.shrink();
                    return widget.controller.quranReadMode == QuranReadMode.mushaf
                        ? _MushafPageView(
                            page: page,
                            palette: p,
                            fontSize: widget.controller.quranFontSize,
                            bookmark: widget.controller.bookmark,
                            onAyahTap: _showAyahSheet,
                          )
                        : _AyatListPageView(
                            page: page,
                            palette: p,
                            fontSize: widget.controller.quranFontSize,
                            bookmark: widget.controller.bookmark,
                            onAyahTap: _showAyahSheet,
                          );
                  },
                )
              : _IndexView(
                  controller: widget.controller,
                  palette: p,
                  tab: _indexTab,
                  query: _searchQuery,
                  onTabChanged: (t) => setState(() => _indexTab = t),
                  onQueryChanged: (q) => setState(() => _searchQuery = q),
                  onSelectPage: _jumpToPage,
                ),
    );
  }
}

class _MushafPageView extends StatelessWidget {
  const _MushafPageView({
    required this.page,
    required this.palette,
    required this.fontSize,
    required this.bookmark,
    required this.onAyahTap,
  });

  final MushafPage page;
  final AlDanafPalette palette;
  final double fontSize;
  final QuranBookmark bookmark;
  final ValueChanged<Ayah> onAyahTap;

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[];
    final buffer = <Ayah>[];

    void flushBuffer() {
      if (buffer.isEmpty) return;
      final chunk = List<Ayah>.from(buffer);
      buffer.clear();
      blocks.add(
        RichText(
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
          text: TextSpan(
            children: chunk.map((ayah) {
              final isBookmarked = bookmark.surahId == ayah.surahId &&
                  bookmark.ayahNumberInSurah == ayah.numberInSurah;
              return TextSpan(
                text:
                    '${ayah.text} ﴿${toArabicDigits(ayah.numberInSurah)}﴾${ayah.hasSajda ? ' ۩' : ''} ',
                style: TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: fontSize,
                  height: 2.05,
                  color: palette.onBackground,
                  backgroundColor:
                      isBookmarked ? palette.mushafHighlight : null,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => onAyahTap(ayah),
              );
            }).toList(),
          ),
        ),
      );
    }

    for (final ayah in page.ayahs) {
      if (ayah.numberInSurah == 1) {
        flushBuffer();
        blocks.add(_SurahHeaderBanner(ayah: ayah, palette: palette));
        if (ayah.showBasmalahBefore) {
          blocks.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: fontSize * 0.95,
                  color: palette.onBackground,
                ),
              ),
            ),
          );
        }
      }
      buffer.add(ayah);
    }
    flushBuffer();

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 4, 10, 84),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: palette.mushafPaper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: palette.mushafFrame.withValues(alpha: 0.55),
          width: 1.4,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...blocks,
            const SizedBox(height: 14),
            Text(
              toArabicDigits(page.pageNumber),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: palette.mushafFrame,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AyatListPageView extends StatelessWidget {
  const _AyatListPageView({
    required this.page,
    required this.palette,
    required this.fontSize,
    required this.bookmark,
    required this.onAyahTap,
  });

  final MushafPage page;
  final AlDanafPalette palette;
  final double fontSize;
  final QuranBookmark bookmark;
  final ValueChanged<Ayah> onAyahTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 92),
      itemCount: page.ayahs.length,
      separatorBuilder: (_, _) => Divider(
        color: palette.outline.withValues(alpha: 0.25),
      ),
      itemBuilder: (context, idx) {
        final ayah = page.ayahs[idx];
        final isBookmarked = bookmark.surahId == ayah.surahId &&
            bookmark.ayahNumberInSurah == ayah.numberInSurah;
        return InkWell(
          onTap: () => onAyahTap(ayah),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isBookmarked ? palette.mushafHighlight : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (ayah.numberInSurah == 1)
                  _SurahHeaderBanner(ayah: ayah, palette: palette),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        toArabicDigits(ayah.numberInSurah),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (isBookmarked)
                      Icon(Icons.bookmark_rounded,
                          size: 18, color: palette.primary),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  ayah.text,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'AmiriQuran',
                    fontSize: fontSize,
                    height: 1.95,
                    color: palette.onBackground,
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

class _SurahHeaderBanner extends StatelessWidget {
  const _SurahHeaderBanner({required this.ayah, required this.palette});
  final Ayah ayah;
  final AlDanafPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: palette.primaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.mushafFrame.withValues(alpha: 0.6)),
      ),
      child: Text(
        ayah.surahName,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: palette.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _IndexView extends StatelessWidget {
  const _IndexView({
    required this.controller,
    required this.palette,
    required this.tab,
    required this.query,
    required this.onTabChanged,
    required this.onQueryChanged,
    required this.onSelectPage,
  });

  final AppController controller;
  final AlDanafPalette palette;
  final int tab;
  final String query;
  final ValueChanged<int> onTabChanged;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<int> onSelectPage;

  @override
  Widget build(BuildContext context) {
    final repo = controller.quranRepo;
    final hasQuery = query.trim().isNotEmpty;
    final results = hasQuery ? repo.search(query) : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: TextField(
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              hintText: 'ابحث عن سورة أو آية…',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: palette.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        if (!hasQuery)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('السور (١١٤)')),
                ButtonSegment(value: 1, label: Text('الأجزاء (٣٠)')),
              ],
              selected: {tab},
              onSelectionChanged: (s) => onTabChanged(s.first),
            ),
          ),
        Expanded(
          child: hasQuery
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                  children: [
                    if (results!.surahs.isNotEmpty) ...[
                      Text('السور',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: palette.primary)),
                      ...results.surahs.map(
                        (s) => ListTile(
                          title: Text(s.name),
                          subtitle: Text(
                              '${s.revelationTypeAr} • ص ${toArabicDigits(s.startPage)}'),
                          onTap: () => onSelectPage(s.startPage),
                        ),
                      ),
                    ],
                    if (results.ayahs.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('الآيات',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: palette.primary)),
                      ...results.ayahs.map(
                        (a) => ListTile(
                          title: Text(
                            a.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontFamily: 'AmiriQuran'),
                          ),
                          subtitle: Text(
                              '${a.surahName} • آية ${toArabicDigits(a.numberInSurah)} (ص ${toArabicDigits(a.page)})'),
                          onTap: () => onSelectPage(a.page),
                        ),
                      ),
                    ],
                    if (results.surahs.isEmpty && results.ayahs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('لا توجد نتائج مطابقة',
                            textAlign: TextAlign.center),
                      ),
                  ],
                )
              : tab == 0
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 92),
                      itemCount: repo.surahs.length,
                      itemBuilder: (_, idx) {
                        final s = repo.surahs[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: palette.primaryContainer,
                              foregroundColor: palette.onPrimaryContainer,
                              child: Text(toArabicDigits(s.id),
                                  style: const TextStyle(fontSize: 12)),
                            ),
                            title: Text(s.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text(
                                '${s.revelationTypeAr} • ${toArabicDigits(s.ayahs.length)} آية'),
                            trailing: Text('ص ${toArabicDigits(s.startPage)}',
                                style: TextStyle(color: palette.primary)),
                            onTap: () => onSelectPage(s.startPage),
                          ),
                        );
                      },
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 92),
                      itemCount: repo.juzList.length,
                      itemBuilder: (_, idx) {
                        final j = repo.juzList[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: palette.primaryContainer,
                              foregroundColor: palette.onPrimaryContainer,
                              child: Text(toArabicDigits(j.number),
                                  style: const TextStyle(fontSize: 12)),
                            ),
                            title: Text('الجزء ${toArabicDigits(j.number)} — ${j.nameAr}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text(
                                '${j.startSurahName} • آية ${toArabicDigits(j.startAyahNumber)}'),
                            trailing: Text('ص ${toArabicDigits(j.startPage)}',
                                style: TextStyle(color: palette.primary)),
                            onTap: () => onSelectPage(j.startPage),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
