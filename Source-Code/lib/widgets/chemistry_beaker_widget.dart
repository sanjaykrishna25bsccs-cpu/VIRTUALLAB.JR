import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/chemistry_reaction.dart';

class ChemistryBeakerWidget extends StatefulWidget {
  final ChemistryReaction? reaction;
  final String? materialA;
  final String? materialB;
  final bool mixed;

  const ChemistryBeakerWidget({
    super.key,
    required this.reaction,
    required this.materialA,
    required this.materialB,
    required this.mixed,
  });

  @override
  State<ChemistryBeakerWidget> createState() => _ChemistryBeakerWidgetState();
}

class _ChemistryBeakerWidgetState extends State<ChemistryBeakerWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 195,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _BeakerPainter(
              reaction: widget.reaction,
              hasA: widget.materialA != null,
              hasB: widget.materialB != null,
              mixed: widget.mixed,
              t: _controller.value,
              isDark: isDark,
            ),
          );
        },
      ),
    );
  }
}

class _BeakerPainter extends CustomPainter {
  final ChemistryReaction? reaction;
  final bool hasA;
  final bool hasB;
  final bool mixed;
  final double t;
  final bool isDark;

  _BeakerPainter({
    required this.reaction,
    required this.hasA,
    required this.hasB,
    required this.mixed,
    required this.t,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final bottom = size.height - 20;
    const beakerWidth = 126.0;
    const beakerHeight = 140.0;
    final left = cx - beakerWidth / 2;
    final right = cx + beakerWidth / 2;
    final top = bottom - beakerHeight;

    // Soft lab table shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, bottom + 6), width: 150, height: 14),
      Paint()..color = (isDark ? Colors.black : Colors.teal.shade900).withValues(alpha: 0.14),
    );

    final beakerPath = Path()
      ..moveTo(left + 4, top)
      ..lineTo(left + 4, bottom - 18)
      ..quadraticBezierTo(left + 4, bottom, left + 22, bottom)
      ..lineTo(right - 22, bottom)
      ..quadraticBezierTo(right - 4, bottom, right - 4, bottom - 18)
      ..lineTo(right - 4, top)
      ..close();

    // Clip liquid inside beaker
    canvas.save();
    canvas.clipPath(beakerPath);

    final double fillFraction = mixed
        ? (reaction != null ? 0.68 : 0.45)
        : (hasA && hasB ? 0.48 : (hasA || hasB ? 0.28 : 0.0));

    if (fillFraction > 0) {
      final liquidTop = bottom - (beakerHeight * fillFraction);
      final Color liquidColor = reaction?.liquidColor ??
          (mixed ? Colors.blueGrey.shade200 : const Color(0xFFB2DFDB));

      if (reaction?.visualType == 'layers') {
        // Water bottom layer
        canvas.drawRect(
          Rect.fromLTRB(left, liquidTop + 34, right, bottom),
          Paint()..color = const Color(0xFF4FC3F7).withValues(alpha: 0.85),
        );
        // Oil top layer (floating)
        final wave = math.sin(t * math.pi * 2) * 2.5;
        canvas.drawRect(
          Rect.fromLTRB(left, liquidTop + wave, right, liquidTop + 34),
          Paint()..color = const Color(0xFFFFCA28).withValues(alpha: 0.88),
        );
      } else {
        final wavePath = Path()..moveTo(left, bottom)..lineTo(left, liquidTop);
        for (double x = left; x <= right; x += 6) {
          final dy = math.sin(((x - left) / beakerWidth * math.pi * 2) + t * math.pi * 2) *
              (reaction?.visualType == 'fizz' ? 5.5 : 2.8);
          wavePath.lineTo(x, liquidTop + dy);
        }
        wavePath.lineTo(right, bottom);
        wavePath.close();
        canvas.drawPath(wavePath, Paint()..color = liquidColor.withValues(alpha: 0.92));
      }

      // Visual effects by reaction type
      if (reaction?.visualType == 'fizz') {
        final bubblePaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
        for (int i = 0; i < 18; i++) {
          final speed = 0.6 + (i % 4) * 0.2;
          final prog = (t * speed + i * 0.13) % 1.0;
          final bx = left + 16 + ((i * 23) % (beakerWidth - 32));
          final by = bottom - 12 - prog * (beakerHeight * 0.82);
          final r = 3.0 + (i % 3) * 1.8;
          canvas.drawCircle(Offset(bx, by), r, bubblePaint);
        }
        // Foam cap
        for (int i = 0; i < 8; i++) {
          final fx = left + 16 + i * 13;
          final fy = liquidTop - 3 + math.sin(t * math.pi * 4 + i) * 2.5;
          canvas.drawCircle(Offset(fx, fy), 8.5, bubblePaint);
        }
      } else if (reaction?.visualType == 'curd') {
        final curdPaint = Paint()..color = Colors.white.withValues(alpha: 0.92);
        for (int i = 0; i < 12; i++) {
          final bx = left + 22 + ((i * 19) % 82);
          final by = bottom - 14 - (i % 3) * 14 + math.sin(t * math.pi * 2 + i) * 2;
          canvas.drawOval(
            Rect.fromCenter(center: Offset(bx, by), width: 16, height: 10),
            curdPaint,
          );
        }
      } else if (reaction?.visualType == 'indicator') {
        // Swirling pH gradient ribbon
        final swirlPaint = Paint()
          ..color = const Color(0xFF7E57C2).withValues(alpha: 0.35);
        for (int i = 0; i < 6; i++) {
          final sx = cx + math.sin(t * math.pi * 2 + i * 1.1) * 34;
          final sy = liquidTop + 20 + i * 11;
          canvas.drawCircle(Offset(sx, sy), 12, swirlPaint);
        }
      } else if (reaction?.visualType == 'dissolve') {
        final crystalPaint = Paint()
          ..color = Colors.white.withValues(alpha: (1 - t * 0.7).clamp(0.25, 0.9));
        for (int i = 0; i < 14; i++) {
          final angle = t * math.pi * 2 + i * 0.7;
          final sx = cx + math.cos(angle) * (12 + (i % 4) * 10);
          final sy = liquidTop + 22 + ((i * 17) % 58);
          canvas.drawRect(Rect.fromCenter(center: Offset(sx, sy), width: 4, height: 4), crystalPaint);
        }
      }
    }
    canvas.restore();

    // Glass highlight
    canvas.drawLine(
      Offset(left + 14, top + 14),
      Offset(left + 14, bottom - 26),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // Beaker outline
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = isDark ? Colors.teal.shade200 : Colors.blueGrey.shade600;
    canvas.drawPath(beakerPath, outlinePaint);

    // Lip rim
    canvas.drawLine(
      Offset(left - 6, top),
      Offset(right + 6, top),
      outlinePaint..strokeWidth = 4.5,
    );

    // Measurement ticks
    final tickPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.blueGrey.shade700).withValues(alpha: 0.5)
      ..strokeWidth = 2;
    for (int i = 1; i <= 4; i++) {
      final y = bottom - i * 26;
      canvas.drawLine(Offset(right - 22, y), Offset(right - 8, y), tickPaint);
    }

    // Floating gas particles above beaker for fizz
    if (reaction?.visualType == 'fizz') {
      final gasPaint = Paint()..color = reaction!.accentColor.withValues(alpha: 0.55);
      for (int i = 0; i < 6; i++) {
        final prog = (t + i * 0.17) % 1.0;
        final gx = cx - 32 + i * 13 + math.sin(prog * math.pi * 2) * 5;
        final gy = top - 6 - prog * 26;
        canvas.drawCircle(Offset(gx, gy), 3.5 * (1 - prog * 0.5), gasPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BeakerPainter oldDelegate) {
    return oldDelegate.reaction?.id != reaction?.id ||
        oldDelegate.mixed != mixed ||
        oldDelegate.hasA != hasA ||
        oldDelegate.hasB != hasB ||
        oldDelegate.t != t ||
        oldDelegate.isDark != isDark;
  }
}
