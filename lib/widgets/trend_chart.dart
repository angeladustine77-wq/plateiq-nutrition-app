import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/weight_entry.dart';
import '../services/nutrition_calculator.dart';
import '../theme/app_theme.dart';

/// Clean smoothed trend chart showing raw weigh-ins as muted dots and the
/// exponential moving average trendline in vibrant emerald.
class WeightTrendChart extends StatelessWidget {
  const WeightTrendChart({
    super.key,
    required this.entries,
    required this.targetKg,
    required this.useImperial,
    this.height = 180,
  });

  final List<WeightEntry> entries;
  final double targetKg;
  final bool useImperial;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (entries.length < 2) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            'Log at least 2 weigh-ins to reveal your smoothed trendline.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
      );
    }

    final factor = useImperial ? 2.20462 : 1.0;
    final smoothed = NutritionCalculator.smoothWeights(entries)
        .map((e) => e * factor)
        .toList();
    final raw = entries.map((e) => e.weightKg * factor).toList();
    final targetDisplay = targetKg * factor;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrendPainter(
          rawValues: raw,
          smoothedValues: smoothed,
          targetValue: targetDisplay,
          unit: useImperial ? 'lb' : 'kg',
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.rawValues,
    required this.smoothedValues,
    required this.targetValue,
    required this.unit,
  });

  final List<double> rawValues;
  final List<double> smoothedValues;
  final double targetValue;
  final String unit;

  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 40.0;
    const padRight = 14.0;
    const padTop = 14.0;
    const padBottom = 20.0;
    final w = size.width - padLeft - padRight;
    final h = size.height - padTop - padBottom;

    final all = [...rawValues, ...smoothedValues];
    var minV = all.reduce(math.min);
    var maxV = all.reduce(math.max);
    // Pull target slightly into range if close.
    if ((targetValue - minV).abs() < 12) {
      minV = math.min(minV, targetValue);
      maxV = math.max(maxV, targetValue);
    }
    final range = math.max(2.0, (maxV - minV) * 1.25);
    final baseMin = (minV + maxV) / 2 - range / 2;

    double xAt(int i) =>
        padLeft + (w * (i / math.max(1, rawValues.length - 1)));
    double yAt(double v) => padTop + h - ((v - baseMin) / range) * h;

    // Grid lines + Y-axis labels
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final v = baseMin + (range * i / 2);
      final y = yAt(v);
      canvas.drawLine(Offset(padLeft, y), Offset(size.width - padRight, y), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: v.toStringAsFixed(0),
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(padLeft - tp.width - 8, y - tp.height / 2));
    }

    // Target dashed line if within visible bounds
    if (targetValue >= baseMin && targetValue <= baseMin + range) {
      final ty = yAt(targetValue);
      final targetPaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.45)
        ..strokeWidth = 1.2;
      var x = padLeft;
      while (x < size.width - padRight) {
        canvas.drawLine(
          Offset(x, ty),
          Offset(math.min(x + 5, size.width - padRight), ty),
          targetPaint,
        );
        x += 10;
      }
    }

    // Smooth path + gradient fill
    final path = Path();
    for (var i = 0; i < smoothedValues.length; i++) {
      final pt = Offset(xAt(i), yAt(smoothedValues[i]));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        final prev = Offset(xAt(i - 1), yAt(smoothedValues[i - 1]));
        final cx = (prev.dx + pt.dx) / 2;
        path.cubicTo(cx, prev.dy, cx, pt.dy, pt.dx, pt.dy);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(xAt(smoothedValues.length - 1), padTop + h)
      ..lineTo(xAt(0), padTop + h)
      ..close();
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primaryBright.withValues(alpha: 0.22),
          AppColors.primaryBright.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(padLeft, padTop, w, h));
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);

    // Raw dots
    final dotPaint = Paint()
      ..color = AppColors.textMuted.withValues(alpha: 0.45);
    for (var i = 0; i < rawValues.length; i++) {
      canvas.drawCircle(Offset(xAt(i), yAt(rawValues[i])), 3.0, dotPaint);
    }

    // Highlight latest point
    final last = Offset(
      xAt(smoothedValues.length - 1),
      yAt(smoothedValues.last),
    );
    canvas.drawCircle(last, 6.5, Paint()..color = Colors.white);
    canvas.drawCircle(last, 4.5, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(_TrendPainter oldDelegate) =>
      oldDelegate.rawValues != rawValues ||
      oldDelegate.targetValue != targetValue;
}
