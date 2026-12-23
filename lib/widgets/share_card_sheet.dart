import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_theme.dart';
import 'islamic_ornaments.dart';

enum ShareCardThemeOption {
  heritageBeige(
    id: 'heritage_beige',
    titleAr: 'بيج وزيتي',
    bgTop: Color(0xFFF7F2E4),
    bgBottom: Color(0xFFE9DFC7),
    cardBg: Color(0xFFFFFCF3),
    accent: Color(0xFF4B5E26),
    text: Color(0xFF1F2316),
    muted: Color(0xFF6B7058),
  ),
  royalEmerald(
    id: 'royal_emerald',
    titleAr: 'زمردي ليلي',
    bgTop: Color(0xFF061A0D),
    bgBottom: Color(0xFF0E2C18),
    cardBg: Color(0xFF0B2213),
    accent: Color(0xFF34D399),
    text: Color(0xFFECFDF5),
    muted: Color(0xFF9AC5AC),
  ),
  goldNight(
    id: 'gold_night',
    titleAr: 'أسود مذهّب',
    bgTop: Color(0xFF12100B),
    bgBottom: Color(0xFF211B10),
    cardBg: Color(0xFF19150D),
    accent: Color(0xFFD4AF37),
    text: Color(0xFFFAF4E4),
    muted: Color(0xFFC4B68E),
  );

  const ShareCardThemeOption({
    required this.id,
    required this.titleAr,
    required this.bgTop,
    required this.bgBottom,
    required this.cardBg,
    required this.accent,
    required this.text,
    required this.muted,
  });

  final String id;
  final String titleAr;
  final Color bgTop;
  final Color bgBottom;
  final Color cardBg;
  final Color accent;
  final Color text;
  final Color muted;
}

class ShareCardPayload {
  const ShareCardPayload.ayah({
    required this.titleAr,
    required this.mainTextAr,
    required this.footerPrimaryAr,
    required this.footerSecondaryAr,
    this.noteTitleAr,
    this.noteTextAr,
  }) : isQuran = true;

  const ShareCardPayload.hadith({
    required this.titleAr,
    required this.mainTextAr,
    required this.footerPrimaryAr,
    required this.footerSecondaryAr,
    this.noteTitleAr,
    this.noteTextAr,
  }) : isQuran = false;

  final bool isQuran;
  final String titleAr;
  final String mainTextAr;
  final String footerPrimaryAr;
  final String footerSecondaryAr;
  final String? noteTitleAr;
  final String? noteTextAr;
}

Future<void> showShareCardPreviewSheet(
  BuildContext context, {
  required ShareCardPayload payload,
  required AlDanafPalette palette,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _ShareCardPreviewSheet(payload: payload, palette: palette),
  );
}

class _ShareCardPreviewSheet extends StatefulWidget {
  const _ShareCardPreviewSheet({required this.payload, required this.palette});
  final ShareCardPayload payload;
  final AlDanafPalette palette;

  @override
  State<_ShareCardPreviewSheet> createState() => _ShareCardPreviewSheetState();
}

class _ShareCardPreviewSheetState extends State<_ShareCardPreviewSheet> {
  final GlobalKey _repaintKey = GlobalKey();
  ShareCardThemeOption _theme = ShareCardThemeOption.heritageBeige;
  bool _includeNote = true;
  bool _isSharing = false;

  Future<void> _shareAsImage() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      final boundary =
          _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final dir = await getTemporaryDirectory();
      final outDir = Directory('${dir.path}/shared_cards');
      if (!await outDir.exists()) await outDir.create(recursive: true);
      final file = File(
          '${outDir.path}/aldanaf_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: '${widget.payload.mainTextAr}\n— ${widget.payload.footerPrimaryAr}',
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final hasNote = (widget.payload.noteTextAr ?? '').trim().isNotEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: p.outline.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'بطاقة مشاركة مصممة',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: p.onBackground,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: ShareCardThemeOption.values.map((t) {
                  final sel = t == _theme;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => _theme = t),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: sel ? p.primary : p.surfaceContainer,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: sel
                                  ? p.primary
                                  : p.outline.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            t.titleAr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: sel ? p.onPrimary : p.onBackground,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (hasNote) ...[
                const SizedBox(height: 10),
                SwitchListTile.adaptive(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    widget.payload.isQuran
                        ? 'تضمين التفسير المختصر'
                        : 'تضمين الشرح المختصر',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: p.onBackground,
                    ),
                  ),
                  value: _includeNote,
                  onChanged: (v) => setState(() => _includeNote = v),
                ),
              ],
              const SizedBox(height: 10),
              RepaintBoundary(
                key: _repaintKey,
                child: _ShareCardCanvas(
                  payload: widget.payload,
                  theme: _theme,
                  includeNote: _includeNote && hasNote,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: PillButton(
                  text: _isSharing
                      ? 'جاري تجهيز البطاقة...'
                      : 'مشاركة البطاقة كصورة',
                  icon: Icons.share_rounded,
                  enabled: !_isSharing,
                  onClick: _shareAsImage,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareCardCanvas extends StatelessWidget {
  const _ShareCardCanvas({
    required this.payload,
    required this.theme,
    required this.includeNote,
  });

  final ShareCardPayload payload;
  final ShareCardThemeOption theme;
  final bool includeNote;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [theme.bgTop, theme.bgBottom],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.accent.withValues(alpha: 0.55), width: 1.6),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IslamicEightPointStar(size: 20, color: theme.accent),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    payload.titleAr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: theme.accent,
                    ),
                  ),
                ),
                IslamicEightPointStar(size: 20, color: theme.accent),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              payload.mainTextAr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: payload.isQuran ? 'AmiriQuran' : 'Amiri',
                fontSize: payload.isQuran ? 22 : 19,
                height: 1.85,
                color: theme.text,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (includeNote && (payload.noteTextAr ?? '').isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((payload.noteTitleAr ?? '').isNotEmpty)
                      Text(
                        payload.noteTitleAr!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: theme.accent,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      payload.noteTextAr!,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: theme.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Divider(color: theme.accent.withValues(alpha: 0.25), height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payload.footerPrimaryAr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: theme.accent,
                        ),
                      ),
                      if (payload.footerSecondaryAr.isNotEmpty)
                        Text(
                          payload.footerSecondaryAr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  'تطبيق الدنف',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: theme.accent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
