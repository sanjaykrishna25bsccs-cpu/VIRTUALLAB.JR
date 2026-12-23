import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../models/plant_simulation.dart';
import '../../state/app_state.dart';
import '../../widgets/plant_canvas_widget.dart';
import '../../widgets/responsive_body.dart';

class PlantGrowthScreen extends StatefulWidget {
  const PlantGrowthScreen({super.key});

  @override
  State<PlantGrowthScreen> createState() => _PlantGrowthScreenState();
}

class _PlantGrowthScreenState extends State<PlantGrowthScreen> {
  double _water = 60;
  double _sunlight = 70;
  int _day = 1;
  Timer? _autoTimer;

  PlantSimulation get _sim => PlantSimulation(
        water: _water,
        sunlight: _sunlight,
        day: _day,
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<AppState>();
      state.markExperimentStarted('plant');
      final w = state.getFlag<num>('plant_water');
      final s = state.getFlag<num>('plant_sunlight');
      final d = state.getFlag<num>('plant_day');
      setState(() {
        _water = (w?.toDouble() ?? 60).clamp(0, 100);
        _sunlight = (s?.toDouble() ?? 70).clamp(0, 100);
        _day = (d?.toInt() ?? 1).clamp(1, 30);
      });
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }

  Future<void> _persist() async {
    final state = context.read<AppState>();
    final sim = _sim;
    await state.setFlag('plant_water', _water.round());
    await state.setFlag('plant_sunlight', _sunlight.round());
    await state.setFlag('plant_day', _day);
    await state.setFlag('plant_stage', sim.stageLabel);
    if (sim.isCompletedCondition) {
      final isNew = await state.markExperimentCompleted('plant');
      if (isNew && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your plant bloomed! Plant Growth experiment completed.'),
          ),
        );
      }
    }
  }

  Future<void> _advanceDays(int count) async {
    setState(() => _day = (_day + count).clamp(1, 30));
    await _persist();
    if (_day >= 30 && _autoTimer != null) {
      _toggleAutoGrow();
    }
  }

  void _toggleAutoGrow() {
    if (_autoTimer != null) {
      _autoTimer!.cancel();
      setState(() => _autoTimer = null);
      return;
    }
    if (_day >= 30) {
      setState(() => _day = 1);
    }
    _autoTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      _advanceDays(1);
    });
    setState(() {});
  }

  Future<void> _reset() async {
    _autoTimer?.cancel();
    setState(() {
      _autoTimer = null;
      _water = 60;
      _sunlight = 70;
      _day = 1;
    });
    await _persist();
  }

  void _openNotebook() {
    Navigator.pushNamed(context, AppRoutes.notebook, arguments: 'Plant Growth');
  }

  @override
  Widget build(BuildContext context) {
    final sim = _sim;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Growth Lab'),
        actions: [
          IconButton(
            tooltip: 'Reset simulation',
            onPressed: _reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          sim.stageLabel,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: sim.stageColor,
                              ),
                        ),
                        Chip(
                          avatar: const Icon(Icons.calendar_today, size: 15),
                          label: Text('Day $_day / 30'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    PlantCanvasWidget(simulation: sim),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Health', style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: sim.healthScore,
                              minHeight: 10,
                              color: sim.stageColor,
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${sim.healthPercent}%',
                          style: TextStyle(fontWeight: FontWeight.w700, color: sim.stageColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      sim.stageMessage,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    _GrowthStageStrip(stage: sim.stage),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Environment Controls',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    _SliderHeader(
                      icon: Icons.water_drop_rounded,
                      color: Colors.blue,
                      label: 'Water Level',
                      valueText: '${_water.round()}%',
                      status: sim.waterStatus,
                    ),
                    Slider(
                      value: _water,
                      min: 0,
                      max: 100,
                      divisions: 20,
                      activeColor: Colors.blue,
                      label: '${_water.round()}%',
                      onChanged: (v) => setState(() => _water = v),
                      onChangeEnd: (_) => _persist(),
                    ),
                    const SizedBox(height: 6),
                    _SliderHeader(
                      icon: Icons.wb_sunny_rounded,
                      color: Colors.amber.shade700,
                      label: 'Sunlight Level',
                      valueText: '${_sunlight.round()}%',
                      status: sim.sunlightStatus,
                    ),
                    Slider(
                      value: _sunlight,
                      min: 0,
                      max: 100,
                      divisions: 20,
                      activeColor: Colors.amber.shade700,
                      label: '${_sunlight.round()}%',
                      onChanged: (v) => setState(() => _sunlight = v),
                      onChangeEnd: (_) => _persist(),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _day < 30 ? () => _advanceDays(1) : null,
                          icon: const Icon(Icons.skip_next_rounded),
                          label: const Text('+1 Day'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: _day < 30 ? () => _advanceDays(5) : null,
                          icon: const Icon(Icons.fast_forward_rounded),
                          label: const Text('+5 Days'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _toggleAutoGrow,
                          icon: Icon(_autoTimer != null ? Icons.pause_rounded : Icons.play_arrow_rounded),
                          label: Text(_autoTimer != null ? 'Pause' : 'Auto Grow'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              onPressed: _openNotebook,
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('Record Growth Observation'),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.eco_rounded, color: Colors.green.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Why Water & Sunlight Matter',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Water carries dissolved nutrients from the soil up into the stem and keeps leaves firm.',
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '• Sunlight powers photosynthesis — green leaves use light, water, and air to make food.',
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '• Too little or too much of either resource stresses the plant and slows down growth.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SliderHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String valueText;
  final String status;

  const _SliderHeader({
    required this.icon,
    required this.color,
    required this.label,
    required this.valueText,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isIdeal = status == 'Ideal';
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text('$label: $valueText', style: const TextStyle(fontWeight: FontWeight.w600)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: (isIdeal ? Colors.green : Colors.orange).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isIdeal ? Colors.green.shade800 : Colors.orange.shade900,
            ),
          ),
        ),
      ],
    );
  }
}

class _GrowthStageStrip extends StatelessWidget {
  final PlantStage stage;
  const _GrowthStageStrip({required this.stage});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (PlantStage.seed, 'Seed'),
      (PlantStage.sprout, 'Sprout'),
      (PlantStage.youngPlant, 'Young'),
      (PlantStage.healthyPlant, 'Bloom'),
    ];
    final activeIndex = stage == PlantStage.struggling
        ? -1
        : steps.indexWhere((s) => s.$1 == stage);

    return Row(
      children: List.generate(steps.length, (i) {
        final reached = activeIndex >= i;
        return Expanded(
          child: Column(
            children: [
              Container(
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: reached
                      ? Colors.green.shade600
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                steps[i].$2,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: reached ? FontWeight.w700 : FontWeight.w400,
                  color: reached
                      ? Colors.green.shade700
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
