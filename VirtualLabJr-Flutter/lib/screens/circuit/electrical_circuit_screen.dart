import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/circuit_simulation.dart';
import '../../models/notebook_entry.dart';
import '../../state/app_state.dart';

class ElectricalCircuitScreen extends StatefulWidget {
  const ElectricalCircuitScreen({super.key});

  @override
  State<ElectricalCircuitScreen> createState() => _ElectricalCircuitScreenState();
}

class _ElectricalCircuitScreenState extends State<ElectricalCircuitScreen>
    with SingleTickerProviderStateMixin {
  CircuitSimulation _sim = const CircuitSimulation();
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().markExperimentStarted('circuit');
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _update(CircuitSimulation next) async {
    setState(() => _sim = next);
    if (next.isCircuitComplete) {
      final isNew = await context.read<AppState>().markExperimentCompleted(
            'circuit',
            label: 'Electrical Circuit Simulator',
            emoji: '⚡',
          );
      if (isNew && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚡ Circuit complete! Progress saved offline.'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    }
  }

  Future<void> _saveNote() async {
    final now = DateTime.now();
    await context.read<AppState>().addNotebookEntry(
          NotebookEntry(
            id: 'note_${now.millisecondsSinceEpoch}',
            experimentName: 'Electrical Circuit Simulator',
            category: 'circuit',
            observation: _sim.isCircuitComplete
                ? 'All 5 components connected and switch ON. Bulb lit brightly at ${_sim.voltageReading} and ${_sim.currentReading}.'
                : 'Circuit state: ${_sim.statusLabel}. Current remained at ${_sim.currentReading}.',
            conclusion: _sim.isCircuitComplete
                ? 'Electric current flows only through a complete closed loop.'
                : 'Any disconnected wire or open switch breaks the path and stops current flow.',
            createdAt: now,
            updatedAt: now,
          ),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📓 Observation saved to Lab Notebook!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final flowing = _sim.isCircuitComplete;
    final statusColor = flowing
        ? AppTheme.successGreen
        : _sim.allComponentsConnected
            ? AppTheme.primaryBlue
            : AppTheme.warningAmber;

    return Scaffold(
      appBar: AppBar(title: const Text('Circuit Simulator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.25)),
                  ),
                  child: const Row(
                    children: [
                      Text('⚠️', style: TextStyle(fontSize: 18)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Digital Simulation: Safely models low-voltage DC electricity. Never experiment with household mains power!',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Diagram Stage
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFF0E172A)
                                : const Color(0xFFF0F6FF),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.25)),
                          ),
                          child: AspectRatio(
                            aspectRatio: 560 / 320,
                            child: AnimatedBuilder(
                              animation: _anim,
                              builder: (_, __) => CustomPaint(
                                painter: _CircuitPainter(sim: _sim, phase: _anim.value),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _sim.statusLabel,
                                  style: TextStyle(fontWeight: FontWeight.w900, color: statusColor),
                                ),
                              ),
                              Text(
                                '⚡ ${_sim.voltageReading}   🔌 ${_sim.currentReading}',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _sim.statusMessage,
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Controls Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Circuit Components',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Connect all 5 parts, then flip the switch ON.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _CompChip(
                              label: '🔋 Battery 9V',
                              connected: _sim.batteryConnected,
                              onTap: () => _update(_sim.copyWith(batteryConnected: !_sim.batteryConnected)),
                            ),
                            _CompChip(
                              label: '💡 Light Bulb',
                              connected: _sim.bulbConnected,
                              onTap: () => _update(_sim.copyWith(bulbConnected: !_sim.bulbConnected)),
                            ),
                            _CompChip(
                              label: '〰️ Wire A (Top)',
                              connected: _sim.wireAConnected,
                              onTap: () => _update(_sim.copyWith(wireAConnected: !_sim.wireAConnected)),
                            ),
                            _CompChip(
                              label: '〰️ Wire B (Bot)',
                              connected: _sim.wireBConnected,
                              onTap: () => _update(_sim.copyWith(wireBConnected: !_sim.wireBConnected)),
                            ),
                            _CompChip(
                              label: '🎚️ Switch Unit',
                              connected: _sim.switchConnected,
                              onTap: () => _update(
                                _sim.copyWith(
                                  switchConnected: !_sim.switchConnected,
                                  switchOn: _sim.switchConnected ? false : _sim.switchOn,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _sim.switchConnected
                                ? () => _update(_sim.copyWith(switchOn: !_sim.switchOn))
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: _sim.switchOn && _sim.switchConnected
                                  ? AppTheme.successGreen
                                  : AppTheme.primaryIndigo,
                            ),
                            icon: Icon(_sim.switchOn ? Icons.power_rounded : Icons.power_off_rounded),
                            label: Text(_sim.switchOn ? 'Switch is ON — Tap to Turn OFF' : 'Switch is OFF — Tap to Turn ON'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () => _update(
                                const CircuitSimulation(
                                  batteryConnected: true,
                                  wireAConnected: true,
                                  wireBConnected: true,
                                  bulbConnected: true,
                                  switchConnected: true,
                                  switchOn: true,
                                ),
                              ),
                              icon: const Icon(Icons.bolt_rounded),
                              label: const Text('Auto-Connect'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _update(const CircuitSimulation()),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Reset'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _saveNote,
                              icon: const Icon(Icons.note_add_outlined),
                              label: const Text('Save Note'),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        const Text('How It Works', style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                          'A bulb lights up only when electricity has an unbroken path called a closed circuit. The 9V battery pushes charges through Wire A, the bulb filament, the closed switch, and back via Wire B.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompChip extends StatelessWidget {
  const _CompChip({required this.label, required this.connected, required this.onTap});

  final String label;
  final bool connected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
      selected: connected,
      selectedColor: AppTheme.successGreen.withValues(alpha: 0.2),
      checkmarkColor: AppTheme.successGreen,
      onSelected: (_) => onTap(),
    );
  }
}

class _CircuitPainter extends CustomPainter {
  _CircuitPainter({required this.sim, required this.phase});

  final CircuitSimulation sim;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 560;
    final sy = size.height / 320;
    canvas.save();
    canvas.scale(sx, sy);

    final flowing = sim.isCircuitComplete;
    final wireColor = flowing ? AppTheme.accentCyan : AppTheme.primaryBlue;
    final openColor = const Color(0xFF94A3B8);

    // Subtle Grid
    final gridPaint = Paint()
      ..color = AppTheme.primaryIndigo.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (double x = 0; x <= 560; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, 320), gridPaint);
    }
    for (double y = 0; y <= 320; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(560, y), gridPaint);
    }

    // Side vertical wires
    final leftLine = Paint()
      ..color = sim.batteryConnected ? wireColor : openColor
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(90, 80), const Offset(90, 240), leftLine);

    final rightLine = Paint()
      ..color = sim.bulbConnected ? wireColor : openColor
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(470, 80), const Offset(470, 240), rightLine);

    // Top Wire A
    final topPaint = Paint()
      ..color = sim.wireAConnected ? wireColor : openColor
      ..strokeWidth = sim.wireAConnected ? 7 : 4
      ..strokeCap = StrokeCap.round;
    if (sim.wireAConnected) {
      canvas.drawLine(const Offset(90, 80), const Offset(470, 80), topPaint);
    } else {
      _drawDashedLine(canvas, const Offset(90, 80), const Offset(470, 80), topPaint, 10, 8, 0);
    }

    // Bottom Wire B
    final botPaint = Paint()
      ..color = sim.wireBConnected ? wireColor : openColor
      ..strokeWidth = sim.wireBConnected ? 7 : 4
      ..strokeCap = StrokeCap.round;
    if (sim.wireBConnected) {
      canvas.drawLine(const Offset(90, 240), const Offset(225, 240), botPaint);
      canvas.drawLine(const Offset(335, 240), const Offset(470, 240), botPaint);
    } else {
      _drawDashedLine(canvas, const Offset(90, 240), const Offset(225, 240), botPaint, 9, 7, 0);
      _drawDashedLine(canvas, const Offset(335, 240), const Offset(470, 240), botPaint, 9, 7, 0);
    }

    // Animated current flow dashes
    if (flowing) {
      final flowPaint = Paint()
        ..color = const Color(0xFFFEF08A)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      final shift = phase * 24;
      _drawDashedLine(canvas, const Offset(90, 80), const Offset(470, 80), flowPaint, 10, 14, shift);
      _drawDashedLine(canvas, const Offset(470, 80), const Offset(470, 240), flowPaint, 10, 14, shift);
      _drawDashedLine(canvas, const Offset(470, 240), const Offset(335, 240), flowPaint, 10, 14, shift);
      _drawDashedLine(canvas, const Offset(225, 240), const Offset(90, 240), flowPaint, 10, 14, shift);
      _drawDashedLine(canvas, const Offset(90, 240), const Offset(90, 80), flowPaint, 10, 14, shift);
    }

    // Corner joints
    final jointPaint = Paint()..color = const Color(0xFF0F172A);
    for (final pt in const [Offset(90, 80), Offset(470, 80), Offset(90, 240), Offset(470, 240)]) {
      canvas.drawCircle(pt, 6, jointPaint);
    }

    // Battery
    if (sim.batteryConnected) {
      final bodyRect = RRect.fromRectAndRadius(const Rect.fromLTWH(64, 122, 52, 78), const Radius.circular(10));
      canvas.drawRRect(
        bodyRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.primaryBlue, AppTheme.primaryPurple],
          ).createShader(bodyRect.outerRect),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(78, 112, 24, 11), const Radius.circular(3)),
        Paint()..color = AppTheme.warningAmber,
      );
      _drawText(canvas, '+', const Offset(90, 134), const TextStyle(color: Color(0xFFFDE047), fontSize: 16, fontWeight: FontWeight.w900));
      _drawText(canvas, '9V', const Offset(90, 160), const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900));
      _drawText(canvas, '−', const Offset(90, 184), const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900));
    } else {
      _drawSlot(canvas, const Rect.fromLTWH(60, 120, 60, 80), 'Battery');
    }

    // Light Bulb
    if (sim.bulbConnected) {
      if (flowing) {
        final glowR = 72 + math.sin(phase * 2 * math.pi) * 6;
        canvas.drawCircle(
          const Offset(470, 152),
          glowR,
          Paint()
            ..shader = RadialGradient(
              colors: [
                const Color(0xFFFEF08A).withValues(alpha: 0.95),
                const Color(0xFFFDE047).withValues(alpha: 0.45),
                const Color(0xFFF59E0B).withValues(alpha: 0),
              ],
            ).createShader(Rect.fromCircle(center: const Offset(470, 152), radius: glowR)),
        );
      }
      canvas.drawCircle(
        const Offset(470, 152),
        32,
        Paint()..color = flowing ? const Color(0xFFFEF08A) : const Color(0xFFE2E8F0),
      );
      canvas.drawCircle(
        const Offset(470, 152),
        32,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = flowing ? AppTheme.warningAmber : const Color(0xFF64748B),
      );
      // Filament
      final fil = Path()
        ..moveTo(461, 174)
        ..lineTo(461, 154)
        ..lineTo(466, 146)
        ..lineTo(470, 154)
        ..lineTo(474, 146)
        ..lineTo(479, 154)
        ..lineTo(479, 174);
      canvas.drawPath(
        fil,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = flowing ? const Color(0xFFEA580C) : const Color(0xFF64748B),
      );
      // Base
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(455, 178, 30, 20), const Radius.circular(5)),
        Paint()..color = const Color(0xFF475569),
      );
    } else {
      _drawSlot(canvas, const Rect.fromLTWH(438, 122, 64, 74), 'Bulb');
    }

    // Switch
    if (sim.switchConnected) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(225, 226, 110, 28), const Radius.circular(14)),
        Paint()..color = const Color(0xFFE2E8F0),
      );
      canvas.drawCircle(const Offset(242, 240), 8, Paint()..color = sim.switchOn ? AppTheme.successGreen : AppTheme.dangerRed);
      canvas.drawCircle(const Offset(318, 240), 8, Paint()..color = sim.switchOn ? AppTheme.successGreen : const Color(0xFF64748B));
      final endPt = sim.switchOn ? const Offset(318, 240) : const Offset(302, 206);
      canvas.drawLine(
        const Offset(242, 240),
        endPt,
        Paint()
          ..color = sim.switchOn ? AppTheme.successGreen : AppTheme.dangerRed
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
      _drawText(
        canvas,
        sim.switchOn ? 'Switch: ON' : 'Switch: OFF',
        const Offset(280, 274),
        TextStyle(
          color: sim.switchOn ? AppTheme.successGreen : AppTheme.dangerRed,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      );
    } else {
      _drawSlot(canvas, const Rect.fromLTWH(222, 222, 116, 36), 'Switch');
    }

    // Center Legend Box
    final box = RRect.fromRectAndRadius(const Rect.fromLTWH(178, 126, 204, 60), const Radius.circular(14));
    canvas.drawRRect(box, Paint()..color = Colors.white.withValues(alpha: 0.92));
    canvas.drawRRect(
      box,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = flowing ? AppTheme.successGreen : const Color(0xFFCBD5E1),
    );
    _drawText(
      canvas,
      flowing ? '⚡ Current Flowing!' : '⏸ No Current Flow',
      const Offset(280, 148),
      TextStyle(
        color: flowing ? const Color(0xFF047857) : const Color(0xFF334155),
        fontSize: 12.5,
        fontWeight: FontWeight.w800,
      ),
    );
    _drawText(
      canvas,
      flowing ? '${sim.voltageReading} • ${sim.currentReading} • Bulb LIT' : 'Complete loop & turn ON',
      const Offset(280, 168),
      const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w600),
    );

    canvas.restore();
  }

  void _drawSlot(Canvas canvas, Rect rect, String label) {
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(rr, Paint()..color = const Color(0xFFFEF3C7));
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = AppTheme.warningAmber,
    );
    _drawText(
      canvas,
      label,
      rect.center,
      const TextStyle(color: Color(0xFFB45309), fontSize: 11, fontWeight: FontWeight.w800),
    );
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint, double dash, double gap, double shift) {
    final total = (p2 - p1).distance;
    final dir = (p2 - p1) / total;
    final step = dash + gap;
    double dist = (shift % step) - step;
    while (dist < total) {
      final start = dist.clamp(0, total).toDouble();
      final end = (dist + dash).clamp(0, total).toDouble();
      if (end > start) {
        canvas.drawLine(p1 + dir * start, p1 + dir * end, paint);
      }
      dist += step;
    }
  }

  void _drawText(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter old) => old.sim != sim || old.phase != phase;
}
