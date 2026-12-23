import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/hadith_models.dart';
import '../models/quran_models.dart';
import '../services/hadith_repository.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/share_card_sheet.dart';

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key, required this.controller});
  final AppController controller;

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  static const List<String> _topics = [
    'النيات',
    'بني الإسلام',
    'الكلمة الطيبة',
    'الصلاة',
    'البر',
    'الرحمة',
    'الذكر',
    'القرآن',
  ];

  final TextEditingController _searchCtrl = TextEditingController();
  HadithCollection _collection = HadithCollection.all;
  HadithSearchState _state = const HadithSearchState();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _browse();
  }

  Future<void> _browse() async {
    final instant = widget.controller.hadithRepo.getInstantBrowse(_collection);
    setState(() {
      _state = HadithSearchState(
        clusters: instant,
        isLoadingRemote: true,
        statusNoteAr: 'جاري التحديث من الموسوعة...',
      );
    });
    final res = await widget.controller.hadithRepo.browseRemote(_collection);
    if (mounted) setState(() => _state = res);
  }

  void _onQueryChanged(String q) {
    _debounce?.cancel();
    final instant =
        widget.controller.hadithRepo.searchLocalInstant(q, _collection);
    setState(() {
      _state = HadithSearchState(
        clusters: instant,
        isLoadingRemote: q.trim().length >= 2,
        statusNoteAr: q.trim().length >= 2
            ? 'جاري البحث الشامل في الكتب التسعة والدرر السنية...'
            : '',
      );
    });
    if (q.trim().length >= 2) {
      _debounce = Timer(const Duration(milliseconds: 450), () async {
        final res =
            await widget.controller.hadithRepo.searchRemote(q, _collection);
        if (mounted && _searchCtrl.text == q) {
          setState(() => _state = res);
        }
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'موسوعة الحديث الشريف',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: p.onBackground,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _searchCtrl,
                      onChanged: _onQueryChanged,
                      decoration: InputDecoration(
                        hintText: 'ابحث في الصحيحين والسنن والدرر السنية...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _browse();
                                },
                                icon: const Icon(Icons.clear_rounded),
                              )
                            : null,
                        filled: true,
                        fillColor: p.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(
                              color: p.outline.withValues(alpha: 0.3)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _topics.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemBuilder: (_, idx) {
                          final topic = _topics[idx];
                          return ActionChip(
                            label: Text(topic),
                            onPressed: () {
                              _searchCtrl.text = topic;
                              _onQueryChanged(topic);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: HadithCollection.values.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final col = HadithCollection.values[idx];
                          final sel = col == _collection;
                          return ChoiceChip(
                            label: Text(col.titleAr),
                            selected: sel,
                            onSelected: (_) {
                              setState(() => _collection = col);
                              if (_searchCtrl.text.trim().length >= 2) {
                                _onQueryChanged(_searchCtrl.text);
                              } else {
                                _browse();
                              }
                            },
                          );
                        },
                      ),
                    ),
                    if (_state.statusNoteAr.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (_state.isLoadingRemote) ...[
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: p.primary),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: Text(
                              _state.statusNoteAr,
                              style: TextStyle(
                                  fontSize: 12, color: p.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
              sliver: SliverList.separated(
                itemCount: _state.clusters.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, idx) {
                  final cluster = _state.clusters[idx];
                  return _HadithClusterCard(
                    cluster: cluster,
                    palette: p,
                    onTap: () => _openDetailSheet(context, cluster),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetailSheet(BuildContext context, HadithCluster cluster) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: widget.controller.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _HadithDetailSheet(
        controller: widget.controller,
        initialCluster: cluster,
      ),
    );
  }
}

class _HadithClusterCard extends StatelessWidget {
  const _HadithClusterCard({
    required this.cluster,
    required this.palette,
    required this.onTap,
  });

  final HadithCluster cluster;
  final AlDanafPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final auth = cluster.primaryAuthenticity;
    final first = cluster.narrations.isNotEmpty ? cluster.narrations.first : null;
    final booksSummary = cluster.narrations
        .map((n) => n.bookNameAr)
        .toSet()
        .take(3)
        .join(' • ');

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.outline.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: palette.primaryContainer,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    cluster.topicAr,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: palette.onPrimaryContainer,
                    ),
                  ),
                ),
                const Spacer(),
                _AuthenticityBadge(auth: auth),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              cluster.coreMatnAr,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 18,
                height: 1.65,
                color: palette.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    booksSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: palette.primary),
                  ),
                ),
                if (first != null && first.companionNarratorAr.isNotEmpty)
                  Text(
                    first.companionNarratorAr,
                    style: TextStyle(
                        fontSize: 11.5, color: palette.onSurfaceVariant),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthenticityBadge extends StatelessWidget {
  const _AuthenticityBadge({required this.auth});
  final HadithAuthenticity auth;

  @override
  Widget build(BuildContext context) {
    final color = switch (auth) {
      HadithAuthenticity.sahih => const Color(0xFF15803D),
      HadithAuthenticity.hasan => const Color(0xFF0E7490),
      HadithAuthenticity.daif => const Color(0xFFB91C1C),
      HadithAuthenticity.unknown => const Color(0xFF6B7280),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        auth.labelAr,
        style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}

class _HadithDetailSheet extends StatefulWidget {
  const _HadithDetailSheet({
    required this.controller,
    required this.initialCluster,
  });

  final AppController controller;
  final HadithCluster initialCluster;

  @override
  State<_HadithDetailSheet> createState() => _HadithDetailSheetState();
}

class _HadithDetailSheetState extends State<_HadithDetailSheet> {
  late HadithCluster _cluster;
  bool _loadingDetail = false;

  @override
  void initState() {
    super.initState();
    _cluster = widget.initialCluster;
    if ((_cluster.externalHadeethEncId ?? '').isNotEmpty) {
      _loadingDetail = true;
      widget.controller.hadithRepo.enrichClusterDetail(_cluster).then((c) {
        if (mounted) {
          setState(() {
            _cluster = c;
            _loadingDetail = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final first =
        _cluster.narrations.isNotEmpty ? _cluster.narrations.first : null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.82,
        minChildSize: 0.5,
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
                  child: Text(
                    _cluster.titleAr,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: p.primary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Clipboard.setData(
                        ClipboardData(text: _cluster.coreMatnAr));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ الحديث الشريف')),
                    );
                  },
                  icon: Icon(Icons.copy_rounded, color: p.primary),
                ),
                IconButton(
                  onPressed: () => showShareCardPreviewSheet(
                    context,
                    palette: p,
                    payload: ShareCardPayload.hadith(
                      titleAr: 'حديث شريف',
                      mainTextAr: _cluster.coreMatnAr,
                      footerPrimaryAr: first?.bookNameAr ?? _cluster.topicAr,
                      footerSecondaryAr: first?.rulingAr ?? '',
                      noteTitleAr: 'الشرح المختصر',
                      noteTextAr: _cluster.explanationAr,
                    ),
                  ),
                  icon: Icon(Icons.share_rounded, color: p.primary),
                ),
              ],
            ),
            if (_loadingDetail)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: LinearProgressIndicator(color: p.primary),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.mushafPaper,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.mushafFrame.withValues(alpha: 0.4)),
              ),
              child: Text(
                _cluster.coreMatnAr,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  height: 1.85,
                  color: p.onBackground,
                ),
              ),
            ),
            if (_cluster.explanationAr.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'الشرح والفوائد',
                style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: p.onBackground),
              ),
              const SizedBox(height: 6),
              Text(
                _cluster.explanationAr,
                style: TextStyle(
                    fontSize: 14.5, height: 1.7, color: p.onBackground),
              ),
            ],
            if (_cluster.wordMeaningsAr.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'معاني الكلمات',
                style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: p.onBackground),
              ),
              const SizedBox(height: 6),
              for (final w in _cluster.wordMeaningsAr)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• ${w.$1}: ${w.$2}',
                      style: TextStyle(fontSize: 13.5, color: p.onBackground)),
                ),
            ],
            if (_cluster.benefitsAr.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'من فوائد الحديث',
                style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: p.onBackground),
              ),
              const SizedBox(height: 6),
              for (final b in _cluster.benefitsAr)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $b',
                      style: TextStyle(fontSize: 13.5, color: p.onBackground)),
                ),
            ],
            const SizedBox(height: 14),
            Text(
              'الروايات والتخريج (${toArabicDigits(_cluster.narrations.length)})',
              style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: p.onBackground),
            ),
            const SizedBox(height: 8),
            for (final n in _cluster.narrations)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.bookNameAr,
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: p.primary),
                          ),
                        ),
                        _AuthenticityBadge(auth: n.authenticity),
                      ],
                    ),
                    if (n.isnadChainAr.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(n.isnadChainAr,
                          style: TextStyle(
                              fontSize: 12.5, color: p.onSurfaceVariant)),
                    ],
                    const SizedBox(height: 6),
                    Text(n.matnAr,
                        style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 16.5,
                            color: p.onBackground)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
