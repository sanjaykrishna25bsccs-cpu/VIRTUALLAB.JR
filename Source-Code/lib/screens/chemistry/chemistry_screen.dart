import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../data/chemistry_data.dart';
import '../../models/chemistry_reaction.dart';
import '../../state/app_state.dart';
import '../../widgets/chemistry_beaker_widget.dart';
import '../../widgets/responsive_body.dart';

class ChemistryScreen extends StatefulWidget {
  const ChemistryScreen({super.key});

  @override
  State<ChemistryScreen> createState() => _ChemistryScreenState();
}

class _ChemistryScreenState extends State<ChemistryScreen> {
  String? _materialA;
  String? _materialB;
  ChemistryReaction? _reaction;
  bool _mixed = false;
  String _message = 'Pick two materials below and tap "Mix Materials" to watch the beaker!';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().markExperimentStarted('chemistry');
    });
  }

  Future<void> _mix() async {
    if (_materialA == null || _materialB == null) {
      setState(() {
        _mixed = false;
        _reaction = null;
        _message = 'Please select both Material A and Material B first.';
      });
      return;
    }
    if (_materialA == _materialB) {
      setState(() {
        _mixed = false;
        _reaction = null;
        _message = 'Choose two different materials to test a mixture.';
      });
      return;
    }

    final found = ChemistryData.findReaction(_materialA!, _materialB!);
    setState(() {
      _mixed = true;
      _reaction = found;
      _message = found == null
          ? 'No special reaction is simulated for this pair. Try one of the experiments below!'
          : found.result;
    });

    final state = context.read<AppState>();
    if (found != null) {
      await state.setFlag('chemistry_last', found.id);
      final newlyCompleted = await state.markExperimentCompleted('chemistry');
      if (newlyCompleted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Great discovery! Chemistry Experiments marked completed.'),
          ),
        );
      }
    }
  }

  void _reset() {
    setState(() {
      _materialA = null;
      _materialB = null;
      _reaction = null;
      _mixed = false;
      _message = 'Pick two materials below and tap "Mix Materials" to watch the beaker!';
    });
  }

  void _openNotebook() {
    final title = _reaction != null
        ? 'Chemistry: ${_reaction!.name}'
        : 'Chemistry Experiments';
    Navigator.pushNamed(context, AppRoutes.notebook, arguments: title);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final materials = ChemistryData.allMaterials;
    final reaction = _reaction;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chemistry Lab'),
        actions: [
          IconButton(
            tooltip: 'Reset beaker',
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
              color: scheme.secondaryContainer.withValues(alpha: 0.65),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.health_and_safety_rounded, color: scheme.onSecondaryContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Safe digital simulation: mix everyday materials and learn the science behind each result.',
                        style: TextStyle(color: scheme.onSecondaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Virtual Beaker',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (reaction != null)
                          Chip(
                            label: Text(reaction.categoryLabel, style: const TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: reaction.accentColor.withValues(alpha: 0.14),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ChemistryBeakerWidget(
                      reaction: reaction,
                      materialA: _materialA,
                      materialB: _materialB,
                      mixed: _mixed,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (reaction?.accentColor ?? scheme.primary).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            reaction?.icon ?? Icons.science_outlined,
                            color: reaction?.accentColor ?? scheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _message,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Select Materials',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('matA_$_materialA'),
              initialValue: _materialA,
              decoration: const InputDecoration(
                labelText: 'Material A',
                prefixIcon: Icon(Icons.science_outlined),
              ),
              items: materials
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) => setState(() {
                _materialA = v;
                _mixed = false;
                _reaction = null;
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('matB_$_materialB'),
              initialValue: _materialB,
              decoration: const InputDecoration(
                labelText: 'Material B',
                prefixIcon: Icon(Icons.science_rounded),
              ),
              items: materials
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) => setState(() {
                _materialB = v;
                _mixed = false;
                _reaction = null;
              }),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _mix,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Mix Materials'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reset'),
                ),
              ],
            ),
            if (_mixed && reaction != null) ...[
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailSection(
                        icon: Icons.visibility_rounded,
                        color: reaction.accentColor,
                        title: 'Observation',
                        text: reaction.observation,
                      ),
                      const Divider(height: 22),
                      _DetailSection(
                        icon: Icons.lightbulb_rounded,
                        color: Colors.amber.shade800,
                        title: 'Scientific Explanation',
                        text: reaction.explanation,
                      ),
                      const Divider(height: 22),
                      Row(
                        children: [
                          Icon(Icons.shield_rounded, color: scheme.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Safety Instructions',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...reaction.safety.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_circle_outline, size: 16, color: Colors.teal),
                              const SizedBox(width: 8),
                              Expanded(child: Text(s)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: _openNotebook,
                          icon: const Icon(Icons.edit_note_rounded),
                          label: const Text('Record in Lab Notebook'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Try These Experiments',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...ChemistryData.reactions.map(
              (r) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: r.accentColor.withValues(alpha: 0.14),
                    child: Icon(r.icon, color: r.accentColor),
                  ),
                  title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${r.categoryLabel} • Tap to simulate'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () async {
                    setState(() {
                      _materialA = r.materials[0];
                      _materialB = r.materials[1];
                    });
                    await _mix();
                  },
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

class _DetailSection extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String text;

  const _DetailSection({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(text),
      ],
    );
  }
}
