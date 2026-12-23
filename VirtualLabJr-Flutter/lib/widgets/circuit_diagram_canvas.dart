import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/circuit_simulation.dart';

class CircuitDiagramCanvas extends StatefulWidget {
  final CircuitSimulation simulation;
  final VoidCallback onToggleBattery;
  final VoidCallback onToggleWires;
  final VoidCallback onToggleSwitchConnected;
  final VoidCallback onToggleSwitchPower;

  const CircuitDiagramCanvas({
    super.key,
    required this.simulation,
    required this.onToggleBattery,
    required this.onToggleWires,
    required this.onToggleSwitchConnected,
    required this.onToggleSwitchPower,
  });

  @override
  State<CircuitDiagramCanvas> createState() => _CircuitDiagramCanvasState();
}

class _CircuitDiagramCanvasState extends State<CircuitDiagramCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flowController;

  @override
  void initState() {
    super.initState();
    _flowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _flowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sim = widget.simulation;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.electrical_services_rounded, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Interactive Circuit Board',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (sim.isCircuitComplete
                            ? Colors.green
                            : (sim.allComponentsConnected ? Colors.orange : scheme.outline))
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    sim.isCircuitComplete ? 'FLOWING' : 'OPEN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: sim.isCircuitComplete
                          ? Colors.green.shade700
                          : (sim.allComponentsConnected
                              ? Colors.orange.shade800
                              : scheme.outline),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Tap any component directly on the board to connect or toggle it.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: 1.25,
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF152229) : const Color(0xFFEAF4F2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: sim.isCircuitComplete
                        ? Colors.amber.withValues(alpha: 0.8)
                        : scheme.outlineVariant,
                    width: sim.isCircuitComplete ? 2 : 1,
                  ),
                ),
                child: AnimatedBuilder(
                  animation: _flowController,
                  builder: (context, _) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final h = constraints.maxHeight;
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _CircuitPainter(
                                  simulation: sim,
                                  progress: _flowController.value,
                                  isDark: isDark,
                                ),
                              ),
                            ),
                            // Bulb label (top center)
                            Positioned(
                              top: 6,
                              left: w * 0.25,
                              right: w * 0.25,
                              child: Center(
                                child: _BoardChip(
                                  label: sim.isCircuitComplete ? 'Bulb: ON' : 'Bulb: OFF',
                                  active: sim.isCircuitComplete,
                                  activeColor: Colors.amber.shade700,
                                  onTap: widget.onToggleWires,
                                ),
                              ),
                            ),
                            // Battery tap target (left)
                            Positioned(
                              left: 8,
                              top: h * 0.30,
                              bottom: h * 0.26,
                              width: w * 0.28,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: widget.onToggleBattery,
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: _BoardChip(
                                    label: sim.batteryConnected ? 'Battery ✓' : 'Battery',
                                    active: sim.batteryConnected,
                                    activeColor: Colors.green.shade700,
                                    onTap: widget.onToggleBattery,
                                  ),
                                ),
                              ),
                            ),
                            // Wires tap target (right)
                            Positioned(
                              right: 8,
                              top: h * 0.30,
                              bottom: h * 0.26,
                              width: w * 0.28,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: widget.onToggleWires,
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: _BoardChip(
                                    label: sim.wireConnected ? 'Wires ✓' : 'Wires',
                                    active: sim.wireConnected,
                                    activeColor: Colors.teal.shade700,
                                    onTap: widget.onToggleWires,
                                  ),
                                ),
                              ),
                            ),
                            // Switch tap target (bottom center)
                            Positioned(
                              bottom: 8,
                              left: w * 0.22,
                              right: w * 0.22,
                              child: Center(
                                child: _BoardChip(
                                  label: !sim.switchConnected
                                      ? 'Connect Switch'
                                      : (sim.switchOn ? 'Switch: ON' : 'Switch: OFF'),
                                  active: sim.switchConnected && sim.switchOn,
                                  activeColor: Colors.green.shade700,
                                  warning: sim.switchConnected && !sim.switchOn,
                                  onTap: !sim.switchConnected
                                      ? widget.onToggleSwitchConnected
                                      : widget.onToggleSwitchPower,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardChip extends StatelessWidget {
  final String label;
  final bool active;
  final bool warning;
  final Color activeColor;
  final VoidCallback onTap;

  const _BoardChip({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
    this.warning = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color bg;
    final Color fg;
    final Color border;
    if (active) {
      bg = activeColor;
      fg = Colors.white;
      border = activeColor;
    } else if (warning) {
      bg = Colors.orange.shade600;
      fg = Colors.white;
      border = Colors.orange.shade700;
    } else {
      bg = scheme.surface;
      fg = scheme.onSurface;
      border = scheme.outlineVariant;
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _CircuitPainter extends CustomPainter {
  final CircuitSimulation simulation;
  final double progress;
  final bool isDark;

  _CircuitPainter({
    required this.simulation,
    required this.progress,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final left = size.width * 0.20;
    final right = size.width * 0.80;
    final top = size.height * 0.24;
    final bottom = size.height * 0.78;
    final centerX = size.width * 0.50;
    final centerY = size.height * 0.50;

    final wireOffColor = isDark ? Colors.blueGrey.shade700 : Colors.blueGrey.shade300;
    final wireReadyColor = isDark ? const Color(0xFF4DB6AC) : const Color(0xFF00897B);
    const wireFlowColor = Color(0xFFFFB300);

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Subtle breadboard grid dots
    final dotPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.teal).withValues(alpha: 0.08);
    for (double x = 20; x < size.width; x += 24) {
      for (double y = 20; y < size.height; y += 24) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }

    // Wire paths
    final loopLeft = Path()
      ..moveTo(left, centerY - 22)
      ..lineTo(left, top)
      ..lineTo(centerX - 28, top);
    final loopRight = Path()
      ..moveTo(centerX + 28, top)
      ..lineTo(right, top)
      ..lineTo(right, bottom)
      ..lineTo(centerX + 34, bottom);
    final loopBottomLeft = Path()
      ..moveTo(centerX - 34, bottom)
      ..lineTo(left, bottom)
      ..lineTo(left, centerY + 22);

    Color segmentColor(bool connected) {
      if (simulation.isCircuitComplete) return wireFlowColor;
      return connected ? wireReadyColor : wireOffColor;
    }

    basePaint.color = segmentColor(simulation.batteryConnected && simulation.wireConnected);
    canvas.drawPath(loopLeft, basePaint);
    basePaint.color = segmentColor(simulation.wireConnected);
    canvas.drawPath(loopRight, basePaint);
    basePaint.color = segmentColor(simulation.batteryConnected && simulation.switchConnected);
    canvas.drawPath(loopBottomLeft, basePaint);

    // Draw animated glowing current pulses around the circuit when complete
    if (simulation.isCircuitComplete) {
      final fullPath = Path()
        ..moveTo(left, centerY - 22)
        ..lineTo(left, top)
        ..lineTo(right, top)
        ..lineTo(right, bottom)
        ..lineTo(left, bottom)
        ..lineTo(left, centerY + 22);
      final metrics = fullPath.computeMetrics().toList();
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
        final len = metric.length;
        const pulseCount = 10;
        final pulsePaint = Paint()..color = const Color(0xFFFFF59D);
        final haloPaint = Paint()
          ..color = const Color(0xFFFFA000).withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
        for (int i = 0; i < pulseCount; i++) {
          final dist = ((progress + i / pulseCount) % 1.0) * len;
          final tangent = metric.getTangentForOffset(dist);
          if (tangent != null) {
            canvas.drawCircle(tangent.position, 6, haloPaint);
            canvas.drawCircle(tangent.position, 3.2, pulsePaint);
          }
        }
      }
    }

    // Battery on left
    _drawBattery(canvas, Offset(left, centerY), simulation.batteryConnected);

    // Bulb on top center
    _drawBulb(canvas, Offset(centerX, top), simulation.isCircuitComplete);

    // Switch on bottom center
    _drawSwitch(
      canvas,
      Offset(centerX, bottom),
      simulation.switchConnected,
      simulation.switchOn,
    );

    // Wire coil icon on right
    _drawWireIndicator(canvas, Offset(right, centerY), simulation.wireConnected);
  }

  void _drawBattery(Canvas canvas, Offset center, bool connected) {
    final rect = Rect.fromCenter(center: center, width: 32, height: 48);
    final bodyPaint = Paint()
      ..color = connected ? const Color(0xFF263238) : Colors.blueGrey.shade400;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      bodyPaint,
    );
    // Copper top accent
    final capPaint = Paint()
      ..color = connected ? const Color(0xFFFF9800) : Colors.grey.shade500;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(rect.left, rect.top, rect.width, 13),
        const Radius.circular(4),
      ),
      capPaint,
    );
    // Positive terminal nub
    canvas.drawRect(
      Rect.fromCenter(center: Offset(center.dx, rect.top - 3), width: 12, height: 6),
      Paint()..color = Colors.grey.shade300,
    );
    // + / - symbols
    _drawText(canvas, '+', Offset(center.dx, rect.top + 6), Colors.white, 11);
    _drawText(canvas, '–', Offset(center.dx, rect.bottom - 10), Colors.white, 13);
  }

  void _drawBulb(Canvas canvas, Offset center, bool glowing) {
    if (glowing) {
      final glowRadius = 46 + math.sin(progress * math.pi * 4) * 5;
      canvas.drawCircle(
        center,
        glowRadius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFEE58).withValues(alpha: 0.75),
              const Color(0xFFFFB300).withValues(alpha: 0.28),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: glowRadius)),
      );
    }

    // Screw base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(center.dx, center.dy + 19), width: 20, height: 14),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.blueGrey.shade600,
    );
    // Glass globe
    canvas.drawCircle(
      center,
      22,
      Paint()..color = glowing ? const Color(0xFFFFF176) : (isDark ? Colors.blueGrey.shade800 : Colors.white),
    );
    canvas.drawCircle(
      center,
      22,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = glowing ? const Color(0xFFF57F17) : Colors.blueGrey.shade400,
    );
    // Filament
    final filament = Path()
      ..moveTo(center.dx - 7, center.dy + 10)
      ..lineTo(center.dx - 5, center.dy - 3)
      ..lineTo(center.dx, center.dy + 2)
      ..lineTo(center.dx + 5, center.dy - 3)
      ..lineTo(center.dx + 7, center.dy + 10);
    canvas.drawPath(
      filament,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = glowing ? const Color(0xFFE65100) : Colors.grey.shade500,
    );
  }

  void _drawSwitch(Canvas canvas, Offset center, bool connected, bool isOn) {
    final leftPin = Offset(center.dx - 28, center.dy);
    final rightPin = Offset(center.dx + 28, center.dy);
    final pinColor = connected ? Colors.teal.shade700 : Colors.grey.shade500;

    // Lever arm
    final leverEnd = isOn && connected
        ? rightPin
        : Offset(center.dx + 18, center.dy - 24);
    canvas.drawLine(
      leftPin,
      leverEnd,
      Paint()
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = !connected
            ? Colors.grey.shade400
            : (isOn ? Colors.green.shade600 : Colors.orange.shade700),
    );

    canvas.drawCircle(leftPin, 6.5, Paint()..color = pinColor);
    canvas.drawCircle(rightPin, 6.5, Paint()..color = pinColor);
  }

  void _drawWireIndicator(Canvas canvas, Offset center, bool connected) {
    final bg = connected ? Colors.teal : Colors.blueGrey.shade400;
    canvas.drawCircle(center, 17, Paint()..color = bg);
    final iconPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    final wave = Path()
      ..moveTo(center.dx - 9, center.dy)
      ..quadraticBezierTo(center.dx - 4.5, center.dy - 8, center.dx, center.dy)
      ..quadraticBezierTo(center.dx + 4.5, center.dy + 8, center.dx + 9, center.dy);
    canvas.drawPath(wave, iconPaint);
  }

  void _drawText(Canvas canvas, String text, Offset center, Color color, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter oldDelegate) {
    return oldDelegate.simulation.batteryConnected != simulation.batteryConnected ||
        oldDelegate.simulation.wireConnected != simulation.wireConnected ||
        oldDelegate.simulation.switchConnected != simulation.switchConnected ||
        oldDelegate.simulation.switchOn != simulation.switchOn ||
        oldDelegate.progress != progress ||
        oldDelegate.isDark != isDark;
  }
}
