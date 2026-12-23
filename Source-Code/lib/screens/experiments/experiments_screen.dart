import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/experiment.dart';
import '../../state/app_state.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_title.dart';

class ExperimentsScreen extends StatefulWidget {
  final bool embedded;
  const ExperimentsScreen({super.key, this.embedded = false});

  @override
  State<ExperimentsScreen> createState() => _ExperimentsScreenState();
}

class _ExperimentsScreenState extends State<ExperimentsScreen> {
  String _selectedCategory = 'All';

  IconData _iconFor(Experiment e) {
    switch (e.icon) {
      case 'bolt':
        return Icons.bolt_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'eco':
        return Icons.eco_rounded;
      default:
        return Icons.biotech_rounded;
    }
  }

  Color _accentFor(Experiment e) {
    switch (e.category) {
      case 'Physics':
        return AppTheme.physicsColor;
      case 'Chemistry':
        return AppTheme.chemistryColor;
      case 'Biology':
        return AppTheme.biologyColor;
      default:
        return AppTheme.primaryTeal;
    }
  }

  Color _statusColor(ExperimentStatus status) {
    switch (status) {
      case ExperimentStatus.completed:
        return Colors.green;
      case ExperimentStatus.inProgress:
        return Colors.orange;
      case ExperimentStatus.notStarted:
        return Colors.blueGrey;
    }
  }

  String _statusLabel(ExperimentStatus status) {
    switch (status) {
      case ExperimentStatus.completed:
        return 'Completed';
      case ExperimentStatus.inProgress:
        return 'In progress';
      case ExperimentStatus.notStarted:
        return 'Not started';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final allExperiments = state.experiments;
    final categories = ['All', 'Physics', 'Chemistry', 'Biology'];
    final experiments = _selectedCategory == 'All'
        ? allExperiments
        : allExperiments.where((e) => e.category == _selectedCategory).toList();

    final body = ResponsiveBody(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle(
            title: 'Virtual Experiments',
            subtitle: 'Explore safe interactive science labs offline.',
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                final selected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          ...experiments.map((e) {
            final accent = _accentFor(e);
            final statusColor = _statusColor(e.status);
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () async {
                  await context.read<AppState>().markExperimentStarted(e.id);
                  if (context.mounted) Navigator.pushNamed(context, e.route);
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: accent.withValues(alpha: 0.14),
                        child: Icon(_iconFor(e), color: accent, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    e.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _statusLabel(e.status),
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              e.category,
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(e.description),
                            const SizedBox(height: 12),
                            FilledButton.tonalIcon(
                              onPressed: () async {
                                await context.read<AppState>().markExperimentStarted(e.id);
                                if (context.mounted) Navigator.pushNamed(context, e.route);
                              },
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('Open Experiment'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 10),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.65),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.18),
                child: Icon(Icons.quiz_rounded, color: Theme.of(context).colorScheme.secondary),
              ),
              title: const Text('Ready for a Science Quiz?', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Check what you learned from the virtual labs.'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, AppRoutes.quiz),
            ),
          ),
        ],
      ),
    );

    if (widget.embedded) return SafeArea(child: body);
    return Scaffold(
      appBar: AppBar(title: const Text('Experiments')),
      body: SafeArea(child: body),
    );
  }
}
