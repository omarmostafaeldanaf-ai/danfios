import 'dart:math' as math;
import 'package:flutter/material.dart';

class IslamicEightPointStar extends StatelessWidget {
  const IslamicEightPointStar({
    super.key,
    required this.size,
    required this.color,
    this.strokeWidth = 1.6,
  });

  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _EightPointStarPainter(color: color, strokeWidth: strokeWidth),
    );
  }
}

class _EightPointStarPainter extends CustomPainter {
  const _EightPointStarPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.shortestSide * 0.44;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (final angleDeg in [0.0, 45.0]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final rad = (angleDeg + i * 90 + 45) * math.pi / 180;
        final x = cx + r * math.cos(rad);
        final y = cy + r * math.sin(rad);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }

    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.22,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _EightPointStarPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.text,
    required this.onClick,
    this.icon,
    this.containerColor,
    this.contentColor,
    this.enabled = true,
  });

  final String text;
  final VoidCallback onClick;
  final IconData? icon;
  final Color? containerColor;
  final Color? contentColor;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = containerColor ?? cs.primary;
    final fg = contentColor ?? cs.onPrimary;
    return FilledButton(
      onPressed: enabled ? onClick : null,
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        minimumSize: const Size(0, 48),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class OutlinedPillButton extends StatelessWidget {
  const OutlinedPillButton({
    super.key,
    required this.text,
    required this.onClick,
    this.icon,
    this.borderColor,
    this.contentColor,
  });

  final String text;
  final VoidCallback onClick;
  final IconData? icon;
  final Color? borderColor;
  final Color? contentColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = contentColor ?? cs.primary;
    return OutlinedButton(
      onPressed: onClick,
      style: OutlinedButton.styleFrom(
        foregroundColor: fg,
        side: BorderSide(color: borderColor ?? cs.outline.withValues(alpha: 0.6)),
        minimumSize: const Size(0, 48),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
