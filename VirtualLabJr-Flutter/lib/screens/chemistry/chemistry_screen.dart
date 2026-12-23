import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/notebook_entry.dart';
import '../../state/app_state.dart';

class _PhSample {
  final String id;
  final String name;
  final String emoji;
  final double ph;
  final String type;
  final Color rawColor;
  final Color indicatorColor;
  final String note;

  const _PhSample({
    required this.id,
    required this.name,
    required this.emoji,
    required this.ph,
    required this.type,
    required this.rawColor,
    required this.indicatorColor,
    required this.note,
  });
}

class _Solute {
  final String id;
  final String name;
  final String emoji;
  final String kind; // soluble | insoluble | immiscible
  final Color color;
  final Color waterTint;
  final String description;

  const _Solute({
    required this.id,
    required this.name,
    required this.emoji,
    required this.kind,
    required this.color,
    required this.waterTint,
    required this.description,
  });
}

const List<_PhSample> _phSamples = [
  _PhSample(id: 'lemon', name: 'Lemon Juice', emoji: '🍋', ph: 2.0, type: 'Strong Acid', rawColor: Color(0xFFFEF08A), indicatorColor: Color(0xFFEF4444), note: 'Contains citric acid, giving lemons their sour taste.'),
  _PhSample(id: 'vinegar', name: 'Vinegar', emoji: '🫙', ph: 3.0, type: 'Weak Acid', rawColor: Color(0xFFFDE68A), indicatorColor: Color(0xFFF97316), note: 'Acetic acid solution used in cooking and cleaning.'),
  _PhSample(id: 'water', name: 'Distilled Water', emoji: '💧', ph: 7.0, type: 'Neutral', rawColor: Color(0xFFDBEAFE), indicatorColor: Color(0xFF22C55E), note: 'Pure water is neither acidic nor basic (pH 7).'),
  _PhSample(id: 'baking', name: 'Baking Soda', emoji: '🥄', ph: 8.5, type: 'Weak Base', rawColor: Color(0xFFE2E8F0), indicatorColor: Color(0xFF06B6D4), note: 'Sodium bicarbonate forms a mildly alkaline solution.'),
  _PhSample(id: 'soap', name: 'Soap Water', emoji: '🧼', ph: 9.5, type: 'Base', rawColor: Color(0xFFE0E7FF), indicatorColor: Color(0xFF3B82F6), note: 'Soaps are basic and dissolve grease and oils.'),
  _PhSample(id: 'cleaner', name: 'Sim. Bleach', emoji: '🧴', ph: 12.0, type: 'Strong Base', rawColor: Color(0xFFF3E8FF), indicatorColor: Color(0xFF7C3AED), note: 'Strongly alkaline cleaners must NEVER be handled or mixed in real life.'),
];

const List<_Solute> _solutes = [
  _Solute(id: 'salt', name: 'Table Salt', emoji: '🧂', kind: 'soluble', color: Colors.white, waterTint: Color(0xFFBAE6FD), description: 'Salt ions separate evenly among water molecules, creating a clear solution.'),
  _Solute(id: 'sugar', name: 'Sugar', emoji: '🍬', kind: 'soluble', color: Color(0xFFFDE68A), waterTint: Color(0xFFFEF3C7), description: 'Sugar dissolves smoothly; warm water speeds dissolving because molecules move faster!'),
  _Solute(id: 'sand', name: 'Fine Sand', emoji: '🏖️', kind: 'insoluble', color: Color(0xFFD97706), waterTint: Color(0xFFDBEAFE), description: 'Sand does not dissolve in water — heavy particles sink to the bottom.'),
  _Solute(id: 'oil', name: 'Cooking Oil', emoji: '🛢️', kind: 'immiscible', color: Color(0xFFFACC15), waterTint: Color(0xFFDBEAFE), description: 'Oil and water do not mix! Oil is less dense so it floats on top.'),
];

class ChemistryScreen extends StatefulWidget {
  const ChemistryScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<ChemistryScreen> createState() => _ChemistryScreenState();
}

class _ChemistryScreenState extends State<ChemistryScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  late final AnimationController _anim;

  // Tab 1: Vinegar + Baking Soda
  bool _hasVinegar = true;
  bool _hasBakingSoda = false;
  bool _hasSoap = false;
  bool _vinegarReacted = false;

  // Tab 2: pH Indicator
  String _sampleId = 'lemon';
  bool _indicatorAdded = false;

  // Tab 3: Dissolving
  String _soluteId = 'salt';
  bool _warmWater = false;
  bool _stirred = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 2),
    );
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().markExperimentStarted('chem_vinegar');
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _anim.dispose();
    super.dispose();
  }

  Future<void> _saveNote(String name, String obs, String conc) async {
    final now = DateTime.now();
    await context.read<AppState>().addNotebookEntry(
          NotebookEntry(
            id: 'note_${now.millisecondsSinceEpoch}',
            experimentName: name,
            category: 'chemistry',
            observation: obs,
            conclusion: conc,
            createdAt: now,
            updatedAt: now,
          ),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📓 Saved to Lab Notebook!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chemistry Lab'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '🫧 Vinegar'),
            Tab(text: '🌈 pH Scale'),
            Tab(text: '🧂 Dissolving'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.warningAmber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.warningAmber.withValues(alpha: 0.35)),
              ),
              child: const Row(
                children: [
                  Text('🧪', style: TextStyle(fontSize: 18)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Digital Simulation Only: Not a physical lab experiment. Never mix unknown household chemicals!',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildVinegarTab(),
                _buildIndicatorTab(),
                _buildDissolveTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVinegarTab() {
    final canReact = _hasVinegar && _hasBakingSoda;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AspectRatio(
                    aspectRatio: 480 / 280,
                    child: AnimatedBuilder(
                      animation: _anim,
                      builder: (_, __) => CustomPaint(
                        painter: _VinegarPainter(
                          hasVinegar: _hasVinegar,
                          hasBakingSoda: _hasBakingSoda,
                          hasSoap: _hasSoap,
                          reacted: _vinegarReacted,
                          phase: _anim.value,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Select Materials', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('Vinegar (Acid)'),
                            selected: _hasVinegar,
                            onSelected: (v) => setState(() {
                              _hasVinegar = v;
                              _vinegarReacted = false;
                            }),
                          ),
                          FilterChip(
                            label: const Text('Baking Soda (Base)'),
                            selected: _hasBakingSoda,
                            onSelected: (v) => setState(() {
                              _hasBakingSoda = v;
                              _vinegarReacted = false;
                            }),
                          ),
                          FilterChip(
                            label: const Text('Dish Soap (Foam)'),
                            selected: _hasSoap,
                            onSelected: (v) => setState(() {
                              _hasSoap = v;
                              _vinegarReacted = false;
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: canReact
                                ? () async {
                                    setState(() => _vinegarReacted = true);
                                    final isNew = await context.read<AppState>().markExperimentCompleted(
                                          'chem_vinegar',
                                          label: 'Vinegar & Baking Soda Lab',
                                          emoji: '🫧',
                                        );
                                    if (isNew && mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('🫧 Vinegar & Baking Soda completed!'),
                                          backgroundColor: AppTheme.successGreen,
                                        ),
                                      );
                                    }
                                  }
                                : null,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Start Reaction'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => setState(() {
                              _hasVinegar = true;
                              _hasBakingSoda = false;
                              _hasSoap = false;
                              _vinegarReacted = false;
                            }),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Reset'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _saveNote(
                              'Vinegar & Baking Soda Reaction',
                              _vinegarReacted
                                  ? 'Mixing vinegar and baking soda caused rapid fizzing CO₂ bubbles and cooled the flask (~2°C drop).'
                                  : 'Prepared acid and base materials inside the simulated flask.',
                              'An acid reacts with a carbonate base to release carbon dioxide (CO₂) gas, water, and a salt.',
                            ),
                            icon: const Icon(Icons.note_add_outlined),
                            label: const Text('Save Note'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _EquationBox('CH₃COOH + NaHCO₃ → CH₃COONa + H₂O + CO₂↑'),
                      const SizedBox(height: 8),
                      Text(
                        _vinegarReacted
                            ? 'Endothermic reaction active! Escaping CO₂ gas bubbles ${_hasSoap ? 'trap inside the soap to make violet foam!' : 'inflate the balloon above the flask!'}'
                            : 'Select both Vinegar and Baking Soda, then tap Start Reaction.',
                        style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              _SafetyCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicatorTab() {
    final sample = _phSamples.firstWhere((s) => s.id == _sampleId, orElse: () => _phSamples.first);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AspectRatio(
                    aspectRatio: 480 / 280,
                    child: AnimatedBuilder(
                      animation: _anim,
                      builder: (_, __) => CustomPaint(
                        painter: _IndicatorPainter(
                          sample: sample,
                          indicatorAdded: _indicatorAdded,
                          phase: _anim.value,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Choose a Test Sample', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _phSamples.map((s) {
                          return ChoiceChip(
                            label: Text('${s.emoji} ${s.name}'),
                            selected: s.id == _sampleId,
                            onSelected: (_) => setState(() {
                              _sampleId = s.id;
                              _indicatorAdded = false;
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () async {
                              setState(() => _indicatorAdded = true);
                              final isNew = await context.read<AppState>().markExperimentCompleted(
                                    'chem_indicator',
                                    label: 'pH Indicator Lab',
                                    emoji: '🌈',
                                  );
                              if (isNew && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('🌈 pH Indicator Lab completed!'),
                                    backgroundColor: AppTheme.successGreen,
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.water_drop_rounded),
                            label: const Text('Add pH Indicator'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => setState(() => _indicatorAdded = false),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Reset'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _saveNote(
                              'Acid & Base pH Indicator Test',
                              'Tested ${sample.name} with universal indicator: pH ${sample.ph.toStringAsFixed(1)} (${sample.type}).',
                              'Acids measure below pH 7 (red/orange), pure water is neutral pH 7 (green), and bases measure above pH 7 (cyan/blue/purple).',
                            ),
                            icon: const Icon(Icons.note_add_outlined),
                            label: const Text('Save Note'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Universal pH Scale (0–14)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final pointerX = (sample.ph / 14) * width;
                          return SizedBox(
                            height: 30,
                            child: Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                Container(
                                  height: 18,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFEF4444),
                                        Color(0xFFF97316),
                                        Color(0xFFFACC15),
                                        Color(0xFF22C55E),
                                        Color(0xFF06B6D4),
                                        Color(0xFF3B82F6),
                                        Color(0xFF7C3AED),
                                      ],
                                    ),
                                  ),
                                ),
                                if (_indicatorAdded)
                                  Positioned(
                                    left: (pointerX - 5).clamp(0, width - 10),
                                    child: Container(
                                      width: 10,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0F172A),
                                        border: Border.all(color: Colors.white, width: 2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('0 Acidic', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          Text('7 Neutral', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          Text('14 Basic', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _indicatorAdded
                            ? '${sample.name} is ${sample.type} (pH ${sample.ph.toStringAsFixed(1)}). ${sample.note}'
                            : 'Tap Add pH Indicator to see the colour shift.',
                        style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              _SafetyCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDissolveTab() {
    final solute = _solutes.firstWhere((s) => s.id == _soluteId, orElse: () => _solutes.first);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AspectRatio(
                    aspectRatio: 480 / 280,
                    child: CustomPaint(
                      painter: _DissolvePainter(
                        solute: solute,
                        warmWater: _warmWater,
                        stirred: _stirred,
                      ),
                    ),
                  ),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pick a Substance to Mix', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _solutes.map((s) {
                          return ChoiceChip(
                            label: Text('${s.emoji} ${s.name}'),
                            selected: s.id == _soluteId,
                            onSelected: (_) => setState(() {
                              _soluteId = s.id;
                              _stirred = false;
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('❄️ Cold Water'),
                            selected: !_warmWater,
                            onSelected: (_) => setState(() => _warmWater = false),
                          ),
                          ChoiceChip(
                            label: const Text('🔥 Warm Water'),
                            selected: _warmWater,
                            onSelected: (_) => setState(() => _warmWater = true),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () async {
                              setState(() => _stirred = true);
                              final isNew = await context.read<AppState>().markExperimentCompleted(
                                    'chem_dissolve',
                                    label: 'Dissolving Substances Lab',
                                    emoji: '🧂',
                                  );
                              if (isNew && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('🧂 Dissolving Lab completed!'),
                                    backgroundColor: AppTheme.successGreen,
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.sync_rounded),
                            label: const Text('Stir Mixture'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => setState(() {
                              _stirred = false;
                              _warmWater = false;
                            }),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Reset'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _saveNote(
                              'Dissolving Substances in Water',
                              'Stirred ${solute.name} in ${_warmWater ? 'warm' : 'cold'} water. Result: ${solute.kind}.',
                              solute.description,
                            ),
                            icon: const Icon(Icons.note_add_outlined),
                            label: const Text('Save Note'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _stirred
                            ? '${solute.name} (${solute.kind}): ${solute.description}'
                            : 'Choose water temperature and tap Stir Mixture.',
                        style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              _SafetyCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _EquationBox extends StatelessWidget {
  const _EquationBox(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryIndigo.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryIndigo.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontWeight: FontWeight.w800,
          fontSize: 13,
          color: AppTheme.primaryIndigo,
        ),
      ),
    );
  }
}

class _SafetyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🥽 Safety Instructions (For Real Labs)', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
              '• Always wear safety goggles during hands-on science activities.\n'
              '• Never taste, inhale directly, or touch lab substances with bare hands.\n'
              '• Ask a teacher or parent before trying kitchen-science demonstrations.',
              style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _VinegarPainter extends CustomPainter {
  _VinegarPainter({
    required this.hasVinegar,
    required this.hasBakingSoda,
    required this.hasSoap,
    required this.reacted,
    required this.phase,
  });

  final bool hasVinegar;
  final bool hasBakingSoda;
  final bool hasSoap;
  final bool reacted;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 480, size.height / 280);

    canvas.drawRect(const Rect.fromLTWH(0, 0, 480, 280), Paint()..color = AppTheme.primaryPurple.withValues(alpha: 0.06));
    canvas.drawRect(const Rect.fromLTWH(0, 230, 480, 50), Paint()..color = const Color(0xFFCBD5E1));
    canvas.drawRect(const Rect.fromLTWH(0, 224, 480, 8), Paint()..color = const Color(0xFF94A3B8));

    // Gas balloon
    if (!hasSoap) {
      final scale = reacted ? 1.24 + math.sin(phase * 2 * math.pi) * 0.05 : 0.65;
      canvas.save();
      canvas.translate(240, 72);
      canvas.scale(scale);
      canvas.drawOval(const Rect.fromLTWH(-22, -52, 44, 54), Paint()..color = reacted ? AppTheme.accentCyan : const Color(0xFFA78BFA));
      canvas.restore();
    }

    // Flask liquid
    if (hasVinegar) {
      final liq = Path()
        ..moveTo(196, 170)
        ..lineTo(284, 170)
        ..lineTo(306, 218)
        ..lineTo(174, 218)
        ..close();
      canvas.drawPath(
        liq,
        Paint()
          ..color = reacted
              ? (hasSoap ? const Color(0xFFC4B5FD) : const Color(0xFFE0F2FE))
              : const Color(0xFFFDE68A),
      );
    }

    // Baking soda pile
    if (hasBakingSoda && !reacted) {
      canvas.drawOval(const Rect.fromLTWH(206, 208, 68, 14), Paint()..color = Colors.white);
    }

    // Fizzing foam & rising bubbles
    if (reacted) {
      final bounce = math.sin(phase * 2 * math.pi) * 4;
      for (final c in [Offset(208, 166 + bounce), Offset(228, 158 - bounce), Offset(250, 162 + bounce), Offset(272, 168 - bounce)]) {
        canvas.drawCircle(c, 15, Paint()..color = Colors.white.withValues(alpha: 0.94));
      }
      if (hasSoap) {
        for (final c in [Offset(224, 130 + bounce), Offset(248, 118 - bounce), Offset(238, 86 + bounce), Offset(242, 54 - bounce)]) {
          canvas.drawCircle(c, 16, Paint()..color = const Color(0xFFDDD6FE));
        }
      }
      for (int i = 0; i < 6; i++) {
        final t = (phase + i * 0.17) % 1.0;
        final x = 205.0 + (i * 15) % 72;
        final y = 216 - t * 90;
        canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = Colors.white.withValues(alpha: (1 - t)));
      }
    }

    // Flask outline
    final flask = Path()
      ..moveTo(216, 74)
      ..lineTo(264, 74)
      ..lineTo(259, 124)
      ..lineTo(308, 222)
      ..lineTo(172, 222)
      ..lineTo(221, 124)
      ..close();
    canvas.drawPath(
      flask,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..color = const Color(0xFF475569),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(208, 68, 64, 10), const Radius.circular(5)),
      Paint()..color = const Color(0xFF64748B),
    );

    _drawBadge(canvas, const Rect.fromLTWH(16, 18, 152, 52), '🌡️ TEMP', reacted ? '20°C (−2°C)' : '22°C (Room)', reacted ? AppTheme.accentCyan : const Color(0xFF0F172A));
    _drawBadge(canvas, const Rect.fromLTWH(316, 18, 148, 52), '💨 CO₂ GAS', reacted ? 'HIGH (Fizz!)' : 'None yet', reacted ? AppTheme.successGreen : const Color(0xFF64748B));

    canvas.restore();
  }

  void _drawBadge(Canvas canvas, Rect rect, String title, String value, Color valColor) {
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(rr, Paint()..color = Colors.white.withValues(alpha: 0.92));
    canvas.drawRRect(rr, Paint()..style = PaintingStyle.stroke..color = const Color(0xFFCBD5E1));
    _text(canvas, title, Offset(rect.left + 12, rect.top + 10), const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF64748B)));
    _text(canvas, value, Offset(rect.left + 12, rect.top + 28), TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: valColor));
  }

  void _text(Canvas canvas, String text, Offset pos, TextStyle style) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _VinegarPainter old) => true;
}

class _IndicatorPainter extends CustomPainter {
  _IndicatorPainter({required this.sample, required this.indicatorAdded, required this.phase});

  final _PhSample sample;
  final bool indicatorAdded;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 480, size.height / 280);

    canvas.drawRect(const Rect.fromLTWH(0, 0, 480, 280), Paint()..color = AppTheme.primaryBlue.withValues(alpha: 0.05));
    canvas.drawRect(const Rect.fromLTWH(0, 230, 480, 50), Paint()..color = const Color(0xFFCBD5E1));

    // Dropper
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(232, 20, 16, 20), const Radius.circular(8)), Paint()..color = AppTheme.primaryPurple);
    canvas.drawRect(const Rect.fromLTWH(236, 40, 8, 30), Paint()..color = const Color(0xFFE2E8F0));
    if (indicatorAdded) {
      final dropY = 74 + (phase * 72);
      canvas.drawCircle(Offset(240, dropY), 5, Paint()..color = AppTheme.primaryPurple);
    }

    // Beaker liquid
    final color = indicatorAdded ? sample.indicatorColor : sample.rawColor;
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(176, 148, 128, 76), const Radius.circular(8)), Paint()..color = color);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(172, 114, 136, 114), const Radius.circular(12)),
      Paint()..style = PaintingStyle.stroke..strokeWidth = 3.5..color = const Color(0xFF475569),
    );

    _drawBadge(canvas, const Rect.fromLTWH(16, 18, 152, 52), 'SAMPLE', '${sample.emoji} ${sample.name}', const Color(0xFF0F172A));
    _drawBadge(
      canvas,
      const Rect.fromLTWH(310, 18, 154, 52),
      'pH READING',
      indicatorAdded ? 'pH ${sample.ph.toStringAsFixed(1)}' : 'Add indicator',
      indicatorAdded ? sample.indicatorColor : const Color(0xFF64748B),
    );

    canvas.restore();
  }

  void _drawBadge(Canvas canvas, Rect rect, String title, String value, Color valColor) {
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(rr, Paint()..color = Colors.white.withValues(alpha: 0.92));
    canvas.drawRRect(rr, Paint()..style = PaintingStyle.stroke..color = const Color(0xFFCBD5E1));
    _text(canvas, title, Offset(rect.left + 12, rect.top + 10), const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF64748B)));
    _text(canvas, value, Offset(rect.left + 12, rect.top + 28), TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: valColor));
  }

  void _text(Canvas canvas, String text, Offset pos, TextStyle style) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _IndicatorPainter old) => true;
}

class _DissolvePainter extends CustomPainter {
  _DissolvePainter({required this.solute, required this.warmWater, required this.stirred});

  final _Solute solute;
  final bool warmWater;
  final bool stirred;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 480, size.height / 280);

    canvas.drawRect(const Rect.fromLTWH(0, 0, 480, 280), Paint()..color = AppTheme.accentCyan.withValues(alpha: 0.05));
    canvas.drawRect(const Rect.fromLTWH(0, 230, 480, 50), Paint()..color = const Color(0xFFCBD5E1));

    // Stirring rod
    canvas.drawLine(
      Offset(stirred ? 268 : 254, 68),
      Offset(stirred ? 218 : 230, 202),
      Paint()..color = const Color(0xFF64748B)..strokeWidth = 7..strokeCap = StrokeCap.round,
    );

    // Water
    final isDissolved = stirred && solute.kind == 'soluble';
    final waterColor = isDissolved ? solute.waterTint : (warmWater ? const Color(0xFFBAE6FD) : const Color(0xFFDBEAFE));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(176, 138, 128, 86), const Radius.circular(8)), Paint()..color = waterColor);

    // Particles
    if (solute.kind == 'oil') {
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(176, 138, 128, 18), const Radius.circular(6)), Paint()..color = const Color(0xFFFACC15));
    } else if (solute.kind == 'sand') {
      for (int i = 0; i < 14; i++) {
        final x = 188.0 + (i * 19) % 104;
        final y = stirred ? 210.0 - (i % 3) * 8 : 216.0;
        canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = const Color(0xFFB45309));
      }
    } else if (isDissolved) {
      for (int i = 0; i < 14; i++) {
        final x = 188.0 + (i * 23) % 104;
        final y = 150.0 + (i * 17) % 62;
        canvas.drawCircle(Offset(x, y), 2.3, Paint()..color = solute.color.withValues(alpha: 0.6));
      }
    } else {
      for (int i = 0; i < 12; i++) {
        final x = 200.0 + (i * 13) % 80;
        final y = 216.0 - (i % 2) * 5;
        canvas.drawCircle(Offset(x, y), 4, Paint()..color = solute.color);
      }
    }

    // Beaker rim
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(172, 114, 136, 114), const Radius.circular(12)),
      Paint()..style = PaintingStyle.stroke..strokeWidth = 3.5..color = const Color(0xFF475569),
    );

    if (warmWater) {
      final steam = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = const Color(0xFF94A3B8)..strokeCap = StrokeCap.round;
      for (final x in [206.0, 240.0, 274.0]) {
        final p = Path()..moveTo(x, 106)..quadraticBezierTo(x - 6, 92, x + 2, 78);
        canvas.drawPath(p, steam);
      }
    }

    _drawBadge(canvas, const Rect.fromLTWH(16, 18, 148, 52), 'WATER TEMP', warmWater ? '🔥 Warm (55°C)' : '❄️ Cold (15°C)', warmWater ? const Color(0xFFEA580C) : AppTheme.primaryBlue);
    _drawBadge(
      canvas,
      const Rect.fromLTWH(310, 18, 154, 52),
      'RESULT',
      !stirred ? 'Not stirred' : (solute.kind == 'soluble' ? 'Dissolved!' : solute.kind == 'immiscible' ? 'Floats on top' : 'Sinks'),
      solute.kind == 'soluble' ? AppTheme.successGreen : const Color(0xFFB45309),
    );

    canvas.restore();
  }

  void _drawBadge(Canvas canvas, Rect rect, String title, String value, Color valColor) {
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(rr, Paint()..color = Colors.white.withValues(alpha: 0.92));
    canvas.drawRRect(rr, Paint()..style = PaintingStyle.stroke..color = const Color(0xFFCBD5E1));
    _text(canvas, title, Offset(rect.left + 12, rect.top + 10), const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF64748B)));
    _text(canvas, value, Offset(rect.left + 12, rect.top + 28), TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: valColor));
  }

  void _text(Canvas canvas, String text, Offset pos, TextStyle style) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _DissolvePainter old) =>
      old.solute != solute || old.warmWater != warmWater || old.stirred != stirred;
}
