import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/plant_simulation.dart';

class PlantCanvasWidget extends StatefulWidget {
  final PlantSimulation simulation;

  const PlantCanvasWidget({super.key, required this.simulation});

  @override
  State<PlantCanvasWidget> createState() => _PlantCanvasWidgetState();
}

class _PlantCanvasWidgetState extends State<PlantCanvasWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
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
      height: 250,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _PlantScenePainter(
                sim: widget.simulation,
                t: _controller.value,
                isDark: isDark,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PlantScenePainter extends CustomPainter {
  final PlantSimulation sim;
  final double t;
  final bool isDark;

  _PlantScenePainter({required this.sim, required this.t, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final sunFactor = (sim.sunlight / 100).clamp(0.0, 1.0);
    final waterFactor = (sim.water / 100).clamp(0.0, 1.0);

    // Sky background shifts smoothly with sunlight
    final skyTop = isDark
        ? Color.lerp(const Color(0xFF0D1B2A), const Color(0xFF1F4E5F), sunFactor)!
        : Color.lerp(const Color(0xFFCFD8DC), const Color(0xFF81D4FA), sunFactor)!;
    final skyBottom = isDark
        ? const Color(0xFF1B2E2B)
        : Color.lerp(const Color(0xFFECEFF1), const Color(0xFFE8F5E9), sunFactor)!;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          colors: [skyTop, skyBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    // Sun + animated rays (top right)
    final sunCenter = Offset(size.width - 54, 48);
    if (sunFactor > 0.05) {
      canvas.drawCircle(
        sunCenter,
        24 + sunFactor * 22,
        Paint()
          ..color = const Color(0xFFFFEE58).withValues(alpha: 0.12 + sunFactor * 0.25),
      );
      final rayPaint = Paint()
        ..color = const Color(0xFFFFB300).withValues(alpha: 0.35 + sunFactor * 0.55)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 8; i++) {
        final angle = i * (math.pi / 4) + t * math.pi * 2 * 0.12;
        const inner = 23.0;
        final outer = 29.0 + sunFactor * 10;
        canvas.drawLine(
          Offset(sunCenter.dx + math.cos(angle) * inner, sunCenter.dy + math.sin(angle) * inner),
          Offset(sunCenter.dx + math.cos(angle) * outer, sunCenter.dy + math.sin(angle) * outer),
          rayPaint,
        );
      }
    }
    canvas.drawCircle(
      sunCenter,
      19,
      Paint()
        ..color = Color.lerp(Colors.grey.shade400, const Color(0xFFFFC107), sunFactor)!,
    );

    // Water cloud & droplets (top left)
    final cloudColor = Color.lerp(
      Colors.white.withValues(alpha: 0.5),
      Colors.blueGrey.shade300,
      waterFactor,
    )!;
    const cloudX = 56.0;
    const cloudY = 44.0;
    canvas.drawCircle(Offset(cloudX - 14, cloudY + 4), 14, Paint()..color = cloudColor);
    canvas.drawCircle(Offset(cloudX, cloudY - 3), 18, Paint()..color = cloudColor);
    canvas.drawCircle(Offset(cloudX + 16, cloudY + 4), 14, Paint()..color = cloudColor);

    final dropCount = (waterFactor * 7).round();
    final dropPaint = Paint()..color = const Color(0xFF29B6F6).withValues(alpha: 0.85);
    for (int i = 0; i < dropCount; i++) {
      final prog = (t + i / math.max(dropCount, 1)) % 1.0;
      final dx = cloudX - 16 + (i * 8) % 36;
      final dy = cloudY + 18 + prog * 120;
      canvas.drawOval(Rect.fromCenter(center: Offset(dx, dy), width: 4.5, height: 8.5), dropPaint);
    }

    // Terracotta pot & soil
    final cx = size.width / 2;
    final groundY = size.height - 14;
    final potTopY = groundY - 58;
    final potPath = Path()
      ..moveTo(cx - 56, potTopY)
      ..lineTo(cx + 56, potTopY)
      ..lineTo(cx + 42, groundY)
      ..lineTo(cx - 42, groundY)
      ..close();
    canvas.drawPath(potPath, Paint()..color = const Color(0xFFBF633A));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, potTopY + 5), width: 122, height: 14),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFD87A4A),
    );

    // Soil color reflects moisture level
    final soilColor = Color.lerp(
      const Color(0xFFBCAAA4),
      const Color(0xFF4E342E),
      waterFactor,
    )!;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, potTopY), width: 108, height: 14),
      Paint()..color = soilColor,
    );

    // Draw plant based on stage & health
    final sway = math.sin(t * math.pi * 2) * (sim.stage == PlantStage.struggling ? 2 : 4);
    final droop = sim.stage == PlantStage.struggling ? 26.0 : 0.0;
    final stemBase = Offset(cx, potTopY - 2);

    if (sim.stage == PlantStage.seed) {
      // Seed peeking out of soil
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, potTopY - 4), width: 18, height: 12),
        Paint()..color = const Color(0xFF6D4C41),
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx + 5, potTopY - 12), width: 14, height: 14),
        math.pi,
        math.pi * 0.7,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFF8BC34A),
      );
      return;
    }

    final double height;
    switch (sim.stage) {
      case PlantStage.seed:
        height = 10;
      case PlantStage.sprout:
        height = 46;
      case PlantStage.youngPlant:
        height = 96;
      case PlantStage.healthyPlant:
        height = 128;
      case PlantStage.struggling:
        height = (45 + sim.day * 2.0).clamp(40, 96);
    }

    final stemTip = Offset(cx + sway + droop * 0.7, stemBase.dy - height + droop * 0.45);
    final stemColor = sim.stage == PlantStage.struggling
        ? const Color(0xFF8D6E63)
        : const Color(0xFF388E3C);
    final stemPath = Path()
      ..moveTo(stemBase.dx, stemBase.dy)
      ..quadraticBezierTo(
        cx + sway * 0.3 + droop * 0.25,
        stemBase.dy - height * 0.55,
        stemTip.dx,
        stemTip.dy,
      );
    canvas.drawPath(
      stemPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = sim.stage == PlantStage.healthyPlant ? 8 : 6
        ..strokeCap = StrokeCap.round
        ..color = stemColor,
    );

    final leafColor = sim.stage == PlantStage.struggling
        ? const Color(0xFFAF8B2D)
        : const Color(0xFF43A047);

    // Lower pair of leaves
    _drawLeaf(canvas, Offset(cx + sway * 0.4, stemBase.dy - height * 0.42), -1, 28, leafColor, droop * 0.02);
    _drawLeaf(canvas, Offset(cx + sway * 0.4, stemBase.dy - height * 0.42), 1, 28, leafColor, droop * 0.02);

    if (sim.stage == PlantStage.youngPlant || sim.stage == PlantStage.healthyPlant) {
      _drawLeaf(canvas, Offset(cx + sway * 0.75, stemBase.dy - height * 0.74), -1, 34, const Color(0xFF2E7D32), 0);
      _drawLeaf(canvas, Offset(cx + sway * 0.75, stemBase.dy - height * 0.74), 1, 34, const Color(0xFF2E7D32), 0);
    }

    if (sim.stage == PlantStage.sprout || sim.stage == PlantStage.struggling) {
      _drawLeaf(canvas, stemTip, -1, 20, leafColor, 0.35);
      _drawLeaf(canvas, stemTip, 1, 20, leafColor, 0.35);
    }

    if (sim.stage == PlantStage.healthyPlant) {
      // Blossom flower at stem tip
      final petalPaint = Paint()..color = const Color(0xFFFF7043);
      for (int i = 0; i < 6; i++) {
        final angle = i * (math.pi / 3) + t * 0.3;
        canvas.drawCircle(
          Offset(stemTip.dx + math.cos(angle) * 14, stemTip.dy + math.sin(angle) * 14),
          10,
          petalPaint,
        );
      }
      canvas.drawCircle(stemTip, 10, Paint()..color = const Color(0xFFFFD54F));
    }
  }

  void _drawLeaf(Canvas canvas, Offset origin, double dir, double length, Color color, double extraTilt) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(dir * (0.55 + extraTilt));
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(dir * length * 0.55, -length * 0.45, dir * length, -length * 0.08)
      ..quadraticBezierTo(dir * length * 0.55, length * 0.32, 0, 0);
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PlantScenePainter oldDelegate) {
    return oldDelegate.sim.water != sim.water ||
        oldDelegate.sim.sunlight != sim.sunlight ||
        oldDelegate.sim.day != sim.day ||
        oldDelegate.t != t ||
        oldDelegate.isDark != isDark;
  }
}
