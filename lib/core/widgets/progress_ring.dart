import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../format.dart';

/// Anneau de progression. Affiche un tiret quand la valeur est nulle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    required this.percent,
    this.size = 92,
    this.stroke = 9,
    super.key,
  });

  final double? percent;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final value = percent;
    final label = value == null ? '—' : formatPercentFr(value);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(percent: value, stroke: stroke),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.percent, required this.stroke});

  final double? percent;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.border;
    canvas.drawCircle(center, radius, track);

    final value = percent;
    if (value == null) return;
    final clamped = (value / 100).clamp(0.0, 1.0).toDouble();
    if (clamped == 0) return;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [AppColors.primary, AppColors.accent],
        transform: GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * clamped, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.percent != percent || oldDelegate.stroke != stroke;
}
