import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';
import '../theme/app_theme.dart';

enum SabhaMaterial {
  emeraldAgate('عقيق زمردي', Color(0xFF14532D), Color(0xFF4ADE80)),
  oliveWood('خشب الزيتون', Color(0xFF5C4024), Color(0xFFC2955B)),
  pearlAmber('لؤلؤ وكهرمان', Color(0xFFB4822C), Color(0xFFFAF0D4));

  const SabhaMaterial(this.labelAr, this.darkColor, this.lightColor);
  final String labelAr;
  final Color darkColor;
  final Color lightColor;
}

class RealisticMovingBeadsSabha extends StatefulWidget {
  const RealisticMovingBeadsSabha({
    super.key,
    required this.count,
    required this.totalCount,
    required this.target,
    required this.palette,
    required this.onIncrement,
    required this.onReset,
  });

  final int count;
  final int totalCount;
  final int target;
  final AlDanafPalette palette;
  final VoidCallback onIncrement;
  final VoidCallback onReset;

  @override
  State<RealisticMovingBeadsSabha> createState() =>
      _RealisticMovingBeadsSabhaState();
}

class _RealisticMovingBeadsSabhaState extends State<RealisticMovingBeadsSabha>
    with SingleTickerProviderStateMixin {
  SabhaMaterial _material = SabhaMaterial.emeraldAgate;
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  double _dragAccum = 0;

  void _triggerAdvance() {
    HapticFeedback.lightImpact();
    _anim.forward(from: 0);
    widget.onIncrement();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: SabhaMaterial.values.map((m) {
            final sel = m == _material;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(m.labelAr),
                selected: sel,
                onSelected: (_) => setState(() => _material = m),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _triggerAdvance,
          onHorizontalDragUpdate: (d) {
            _dragAccum += d.delta.dx.abs();
            if (_dragAccum >= 26) {
              _dragAccum = 0;
              _triggerAdvance();
            }
          },
          onHorizontalDragEnd: (_) => _dragAccum = 0,
          child: Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.tertiary.withValues(alpha: 0.35)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _anim,
                  builder: (_, _) => CustomPaint(
                    size: const Size(double.infinity, 220),
                    painter: _SabhaBeadsPainter(
                      material: _material,
                      count: widget.count,
                      shift: 1.0 - _anim.value,
                      cordColor: p.tertiary,
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.primaryContainer,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${toArabicDigits(widget.count)} / ${toArabicDigits(widget.target)}',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: p.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  child: Text(
                    'اضغط أو اسحب لتحريك الخرز • الإجمالي: ${toArabicDigits(widget.totalCount)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: p.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: widget.onReset,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('تصفير الدورة'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: _triggerAdvance,
                icon: const Icon(Icons.add_rounded),
                label: const Text('تسبيح (+١)'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SabhaBeadsPainter extends CustomPainter {
  const _SabhaBeadsPainter({
    required this.material,
    required this.count,
    required this.shift,
    required this.cordColor,
  });

  final SabhaMaterial material;
  final int count;
  final double shift;
  final Color cordColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cordPaint = Paint()
      ..color = cordColor.withValues(alpha: 0.7)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (var i = 0; i <= 40; i++) {
      final t = i / 40;
      final x = t * w;
      final y = h * 0.56 - math.sin(t * math.pi) * 28;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, cordPaint);

    const visibleBeads = 9;
    for (var i = 0; i < visibleBeads; i++) {
      final t = ((i + shift * 0.35) / (visibleBeads - 0.6)).clamp(0.05, 0.95);
      final x = t * w;
      final y = h * 0.56 - math.sin(t * math.pi) * 28;
      final isDivider = (count + i) % 33 == 0;
      final radius = isDivider ? 14.5 : 13.0;
      final shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        colors: isDivider
            ? [const Color(0xFFFFF1B8), const Color(0xFFB78926)]
            : [material.lightColor, material.darkColor],
      ).createShader(Rect.fromCircle(center: Offset(x, y), radius: radius));

      canvas.drawCircle(Offset(x, y), radius, Paint()..shader = shader);
    }
  }

  @override
  bool shouldRepaint(covariant _SabhaBeadsPainter oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.shift != shift ||
      oldDelegate.material != material;
}
