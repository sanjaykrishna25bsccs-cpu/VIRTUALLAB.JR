import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/notebook_entry.dart';
import '../../models/plant_simulation.dart';
import '../../state/app_state.dart';

class PlantGrowthScreen extends StatefulWidget {
  const PlantGrowthScreen({super.key});

  @override
  State<PlantGrowthScreen> createState() => _PlantGrowthScreenState();
}

class _PlantGrowthScreenState extends State<PlantGrowthScreen>
    with SingleTickerProviderStateMixin {
  PlantSimulation _sim = const PlantSimulation();
  Timer? _autoTimer;
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().markExperimentStarted('plant');
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  Future<void> _nextDay() async {
    final next = _sim.advanceDay();
    setState(() => _sim = next);
    if (next.isCompletedCondition) {
      final isNew = await context.read<AppState>().markExperimentCompleted(
            'plant',
            label: 'Plant Growth Simulator',
            emoji: '🌱',
          );
      if (isNew && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🌱 Plant Growth Lab completed!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    }
    if (next.growth >= 100 && _autoTimer != null) {
      _autoTimer?.cancel();
      _autoTimer = null;
      setState(() {});
    }
  }

  void _toggleAuto() {
    if (_autoTimer != null) {
      _autoTimer?.cancel();
      setState(() => _autoTimer = null);
    } else {
      setState(() {
        _autoTimer = Timer.periodic(const Duration(milliseconds: 1000), (_) => _nextDay());
      });
    }
  }

  Future<void> _saveNote() async {
    final now = DateTime.now();
    await context.read<AppState>().addNotebookEntry(
          NotebookEntry(
            id: 'note_${now.millisecondsSinceEpoch}',
            experimentName: 'Plant Growth Simulator',
            category: 'plant',
            observation:
                'Day ${_sim.day} — Water: ${_sim.water.round()}%, Sunlight: ${_sim.sunlight.round()}%. Stage: ${_sim.stageLabel} (${_sim.growth.round()}% growth, ${_sim.health.round()}% health).',
            conclusion: _sim.condition.message,
            createdAt: now,
            updatedAt: now,
          ),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📓 Plant observation saved!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cond = _sim.condition;
    return Scaffold(
      appBar: AppBar(title: const Text('Plant Growth Simulator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: AspectRatio(
                            aspectRatio: 400 / 280,
                            child: AnimatedBuilder(
                              animation: _anim,
                              builder: (_, __) => CustomPaint(
                                painter: _PlantPainter(sim: _sim, phase: _anim.value),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Growth: ${_sim.growth.round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: _sim.growth / 100,
                                      minHeight: 9,
                                      color: AppTheme.successGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Health: ${_sim.health.round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: _sim.health / 100,
                                      minHeight: 9,
                                      color: cond.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            'Seed',
                            'Germination',
                            'Sprout',
                            'Young',
                            'Flowering',
                            'Mature',
                          ].asMap().entries.map((entry) {
                            final num = entry.key + 1;
                            final isCurrent = num == _sim.stageNumber;
                            final reached = num < _sim.stageNumber;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? AppTheme.successGreen
                                    : reached
                                        ? AppTheme.successGreen.withValues(alpha: 0.16)
                                        : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$num. ${entry.value}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: isCurrent
                                      ? Colors.white
                                      : reached
                                          ? AppTheme.successGreen
                                          : Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Environment Controls', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                          'Aim for Water 40–80% & Sunlight 45–85% for optimal growth.',
                          style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('💧 Water Level', style: TextStyle(fontWeight: FontWeight.w700)),
                            Text('${_sim.water.round()}%', style: const TextStyle(fontWeight: FontWeight.w800)),
                          ],
                        ),
                        Slider(
                          value: _sim.water,
                          min: 0,
                          max: 100,
                          activeColor: AppTheme.primaryBlue,
                          onChanged: (v) => setState(() => _sim = _sim.copyWith(water: v)),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('☀️ Sunlight Level', style: TextStyle(fontWeight: FontWeight.w700)),
                            Text('${_sim.sunlight.round()}%', style: const TextStyle(fontWeight: FontWeight.w800)),
                          ],
                        ),
                        Slider(
                          value: _sim.sunlight,
                          min: 0,
                          max: 100,
                          activeColor: AppTheme.warningAmber,
                          onChanged: (v) => setState(() => _sim = _sim.copyWith(sunlight: v)),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: _nextDay,
                              icon: const Icon(Icons.skip_next_rounded),
                              label: const Text('Next Day'),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: _toggleAuto,
                              icon: Icon(_autoTimer != null ? Icons.pause_rounded : Icons.play_arrow_rounded),
                              label: Text(_autoTimer != null ? 'Pause' : 'Auto-Grow'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                _autoTimer?.cancel();
                                _autoTimer = null;
                                setState(() => _sim = const PlantSimulation());
                              },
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
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cond.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: cond.color.withValues(alpha: 0.35)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(cond.label, style: TextStyle(fontWeight: FontWeight.w900, color: cond.color)),
                              const SizedBox(height: 4),
                              Text(cond.message, style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.successGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            '6CO₂ + 6H₂O + Sunlight → C₆H₁₂O₆ + 6O₂',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: Color(0xFF047857),
                            ),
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

class _PlantPainter extends CustomPainter {
  _PlantPainter({required this.sim, required this.phase});

  final PlantSimulation sim;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, size.height / 280);

    final cond = sim.condition;
    final skyTop = sim.sunlight < 25 ? const Color(0xFF94A3B8) : const Color(0xFF7DD3FC);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 400, 280),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [skyTop, const Color(0xFFF0F9FF)],
        ).createShader(const Rect.fromLTWH(0, 0, 400, 280)),
    );

    // Sun with rotating rays
    final sunAlpha = (sim.sunlight / 100).clamp(0.18, 1.0);
    canvas.save();
    canvas.translate(332, 54);
    canvas.rotate(phase * 2 * math.pi);
    final rayPaint = Paint()
      ..color = AppTheme.warningAmber.withValues(alpha: sunAlpha)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(Offset(math.cos(a) * 28, math.sin(a) * 28), Offset(math.cos(a) * 40, math.sin(a) * 40), rayPaint);
    }
    canvas.restore();
    canvas.drawCircle(const Offset(332, 54), 22, Paint()..color = const Color(0xFFFDE047).withValues(alpha: sunAlpha));

    // Cloud
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: sim.sunlight < 40 ? 0.92 : 0.7);
    canvas.drawCircle(const Offset(76, 54), 18, cloudPaint);
    canvas.drawCircle(const Offset(96, 48), 22, cloudPaint);
    canvas.drawCircle(const Offset(118, 56), 16, cloudPaint);

    // Falling raindrops
    if (sim.water >= 40) {
      final dropCount = (sim.water / 12).round().clamp(1, 8);
      final dropPaint = Paint()..color = const Color(0xFF38BDF8);
      for (int i = 0; i < dropCount; i++) {
        final t = (phase + i * 0.14) % 1.0;
        final x = 115.0 + i * 24;
        final y = 58 + t * 140;
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 6, height: 10), dropPaint);
      }
    }

    // Ground & soil
    final soilColor = sim.water < 25
        ? const Color(0xFFB4835A)
        : sim.water > 86
            ? const Color(0xFF3E2723)
            : const Color(0xFF6D4C41);
    canvas.drawRect(const Rect.fromLTWH(0, 218, 400, 62), Paint()..color = const Color(0xFF86EFAC));
    canvas.drawOval(const Rect.fromLTWH(60, 212, 280, 32), Paint()..color = soilColor);
    if (sim.water > 86) {
      canvas.drawOval(const Rect.fromLTWH(90, 218, 220, 14), Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.55));
    }

    // Pot
    final pot = Path()
      ..moveTo(138, 222)
      ..lineTo(262, 222)
      ..lineTo(248, 274)
      ..lineTo(152, 274)
      ..close();
    canvas.drawPath(pot, Paint()..color = const Color(0xFFEA580C));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(130, 212, 140, 16), const Radius.circular(6)), Paint()..color = const Color(0xFFF97316));

    // Plant stage drawing
    final stageNum = sim.stageNumber;
    final stemH = 14 + (sim.growth / 100) * 108;
    final topY = 216 - stemH;
    final droop = (cond.visual == 'wilt' || cond.visual == 'wilt-pale') ? 14.0 : 0.0;
    final leafColor = (cond.visual == 'pale' || cond.visual == 'wilt-pale')
        ? const Color(0xFFC5E1A5)
        : cond.visual == 'wilt'
            ? const Color(0xFF9CCC65)
            : const Color(0xFF22C55E);
    final sway = cond.visual == 'healthy' ? math.sin(phase * 2 * math.pi) * 0.03 : 0.0;

    canvas.save();
    canvas.translate(200, 218);
    canvas.rotate(sway);
    canvas.translate(-200, -218);

    if (stageNum == 1) {
      canvas.drawOval(const Rect.fromLTWH(190, 210, 20, 14), Paint()..color = const Color(0xFFD97706));
    } else {
      final stemPath = Path()
        ..moveTo(200, 218)
        ..quadraticBezierTo(200 + droop * 0.5, 218 - stemH * 0.5, 200 + droop * 0.25, topY);
      canvas.drawPath(
        stemPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (4 + stageNum).clamp(4, 9).toDouble()
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF15803D),
      );

      final leafPaint = Paint()..color = leafColor;
      canvas.drawOval(Rect.fromCenter(center: Offset(174, 218 - stemH * 0.45 + droop * 0.4), width: 38, height: 18), leafPaint);
      canvas.drawOval(Rect.fromCenter(center: Offset(226, 218 - stemH * 0.45 + droop * 0.4), width: 38, height: 18), leafPaint);

      if (stageNum >= 3) {
        canvas.drawOval(Rect.fromCenter(center: Offset(170, topY + 22 + droop * 0.4), width: 42, height: 20), leafPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(230, topY + 22 + droop * 0.4), width: 42, height: 20), leafPaint);
      }

      if (stageNum >= 4) {
        canvas.drawOval(Rect.fromCenter(center: Offset(182, topY + 4), width: 32, height: 16), leafPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(218, topY + 4), width: 32, height: 16), leafPaint);
      }

      if (stageNum >= 5) {
        final cx = 200 + droop * 0.25;
        final cy = topY - 4;
        for (int i = 0; i < 5; i++) {
          final a = i * (2 * math.pi / 5) - math.pi / 2;
          canvas.drawCircle(
            Offset(cx + math.cos(a) * 12, cy + math.sin(a) * 12),
            9,
            Paint()..color = i.isEven ? const Color(0xFFF472B6) : const Color(0xFFA855F7),
          );
        }
        canvas.drawCircle(Offset(cx, cy), 7.5, Paint()..color = const Color(0xFFFDE047));
      }

      if (stageNum >= 6) {
        canvas.drawCircle(Offset(152, topY - 10), 7, Paint()..color = const Color(0xFFEC4899));
        canvas.drawCircle(Offset(248, topY - 10), 7, Paint()..color = AppTheme.primaryPurple);
      }
    }
    canvas.restore();

    // O2 bubbles when healthy & stage >= 3
    if (cond.visual == 'healthy' && stageNum >= 3) {
      for (int i = 0; i < 2; i++) {
        final t = (phase + i * 0.5) % 1.0;
        final x = i == 0 ? 158.0 : 244.0;
        final y = topY + 18 - t * 44;
        canvas.drawCircle(Offset(x, y), 8, Paint()..color = Colors.white.withValues(alpha: (1 - t) * 0.9));
        final tp = TextPainter(
          text: TextSpan(
            text: 'O₂',
            style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.w900, color: AppTheme.primaryBlue.withValues(alpha: 1 - t)),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
      }
    }

    // Day pill
    final pill = RRect.fromRectAndRadius(const Rect.fromLTWH(14, 14, 160, 30), const Radius.circular(15));
    canvas.drawRRect(pill, Paint()..color = Colors.white.withValues(alpha: 0.92));
    final tp = TextPainter(
      text: TextSpan(
        text: 'Day ${sim.day} • ${sim.stageLabel}',
        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 11.5, fontWeight: FontWeight.w800),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(94 - tp.width / 2, 29 - tp.height / 2));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PlantPainter old) => true;
}
