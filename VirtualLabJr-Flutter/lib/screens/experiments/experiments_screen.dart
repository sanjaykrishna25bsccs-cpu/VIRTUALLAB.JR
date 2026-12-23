import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/experiment.dart';
import '../../state/app_state.dart';

class ExperimentsScreen extends StatelessWidget {
  const ExperimentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Experiments')),
      body: const ExperimentsBody(),
    );
  }
}

class ExperimentsBody extends StatefulWidget {
  const ExperimentsBody({super.key});

  @override
  State<ExperimentsBody> createState() => _ExperimentsBodyState();
}

class _ExperimentsBodyState extends State<ExperimentsBody> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all = state.experiments;
    final filtered = _filter == 'All'
        ? all
        : all.where((e) => e.category == _filter).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Virtual Experiments',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                '${state.completedExperimentsCount} of ${state.totalExperimentsCount} completed • Works 100% offline',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.25)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🛡️', style: TextStyle(fontSize: 20)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Every lab is a safe educational simulation designed to teach real science concepts without physical chemicals or live electricity.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'Physics', 'Chemistry', 'Biology'].map((cat) {
                  final selected = _filter == cat;
                  return ChoiceChip(
                    label: Text(cat == 'All' ? 'All (${all.length})' : cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              ...filtered.map((exp) => _ExperimentCard(experiment: exp)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExperimentCard extends StatelessWidget {
  const _ExperimentCard({required this.experiment});

  final Experiment experiment;

  LinearGradient _gradient() {
    switch (experiment.category) {
      case 'Physics':
        return AppTheme.physicsGradient;
      case 'Chemistry':
        return AppTheme.chemistryGradient;
      default:
        return AppTheme.biologyGradient;
    }
  }

  IconData _icon() {
    switch (experiment.icon) {
      case 'bolt':
        return Icons.bolt_rounded;
      case 'bubble_chart':
        return Icons.bubble_chart_rounded;
      case 'palette':
        return Icons.palette_rounded;
      case 'water_drop':
        return Icons.water_drop_rounded;
      case 'eco':
        return Icons.eco_rounded;
      default:
        return Icons.science_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = experiment.status == ExperimentStatus.completed;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: _gradient(),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(_icon(), color: Colors.white, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        experiment.title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        experiment.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                _Badge(label: experiment.category, color: AppTheme.primaryPurple),
                _Badge(label: experiment.duration, color: AppTheme.accentCyan),
                _Badge(
                  label: done ? '✓ Completed' : 'Pending',
                  color: done ? AppTheme.successGreen : AppTheme.warningAmber,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: done
                  ? OutlinedButton(
                      onPressed: () => Navigator.of(context).pushNamed(
                        experiment.route,
                        arguments: experiment.chemTabIndex,
                      ),
                      child: const Text('Replay Simulation →'),
                    )
                  : FilledButton(
                      onPressed: () => Navigator.of(context).pushNamed(
                        experiment.route,
                        arguments: experiment.chemTabIndex,
                      ),
                      child: const Text('Start Experiment →'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: color),
      ),
    );
  }
}
