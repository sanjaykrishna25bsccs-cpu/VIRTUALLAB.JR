import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../models/experiment.dart';
import '../../state/app_state.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_title.dart';

class StudentProgressScreen extends StatelessWidget {
  final bool embedded;
  const StudentProgressScreen({super.key, this.embedded = false});

  Future<void> _confirmReset(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This clears completed experiments, quiz history, and saved lab notebook entries on this device.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await context.read<AppState>().resetAllProgress();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progress reset.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final experiments = state.experiments;
    final completed = state.completedExperimentsCount;
    final total = state.totalExperimentsCount;
    final percent = state.progressPercent;
    final latestQuiz = state.latestQuizResult;
    final bestQuiz = state.bestQuizResult;
    final scheme = Theme.of(context).colorScheme;

    final body = ResponsiveBody(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle(
            title: 'My Progress',
            subtitle: 'Track completed labs, notes, and quiz scores.',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Overall Lab Progress',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${(percent * 100).round()}%',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(value: percent, minHeight: 12),
                  ),
                  const SizedBox(height: 8),
                  Text('$completed of $total experiments completed'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.check_circle_rounded,
                  color: Colors.green,
                  label: 'Completed',
                  value: '$completed / $total',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  icon: Icons.menu_book_rounded,
                  color: Colors.indigo,
                  label: 'Notebook Notes',
                  value: '${state.notebookEntries.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.emoji_events_rounded,
                  color: Colors.amber.shade800,
                  label: 'Best Quiz Score',
                  value: bestQuiz == null ? '-' : '${bestQuiz.score}/${bestQuiz.total}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  icon: Icons.quiz_rounded,
                  color: Colors.teal,
                  label: 'Quiz Attempts',
                  value: '${state.quizResults.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Experiment Status',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...experiments.map((e) {
            final done = e.status == ExperimentStatus.completed;
            final inProgress = e.status == ExperimentStatus.inProgress;
            return Card(
              child: ListTile(
                leading: Icon(
                  done
                      ? Icons.check_circle_rounded
                      : (inProgress ? Icons.timelapse_rounded : Icons.radio_button_unchecked),
                  color: done ? Colors.green : (inProgress ? Colors.orange : Colors.grey),
                ),
                title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(done ? 'Completed' : (inProgress ? 'In progress' : 'Not started')),
                trailing: Text(e.category),
                onTap: () => Navigator.pushNamed(context, e.route),
              ),
            );
          }),
          const SizedBox(height: 12),
          Text(
            'Quiz History',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (latestQuiz == null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.quiz_outlined),
                title: const Text('No quiz taken yet'),
                subtitle: const Text('Test your science knowledge now.'),
                trailing: FilledButton.tonal(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.quiz),
                  child: const Text('Start'),
                ),
              ),
            )
          else
            ...state.quizResults.reversed.take(5).map((r) {
              final dt = r.takenAt.toLocal();
              final stamp =
                  '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
              return Card(
                child: ListTile(
                  leading: Icon(
                    Icons.emoji_events_rounded,
                    color: r.percent >= 70 ? Colors.amber.shade700 : Colors.blueGrey,
                  ),
                  title: Text(r.topic),
                  subtitle: Text('$stamp • ${r.percent.round()}%'),
                  trailing: Text(
                    '${r.score}/${r.total}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              );
            }),
          const SizedBox(height: 10),
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                completed == total && total > 0
                    ? 'Amazing work! You completed every virtual lab. Keep reviewing with the Quiz!'
                    : 'Keep exploring! Open the next experiment and record your observations in the notebook.',
                style: TextStyle(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: () => _confirmReset(context),
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Reset Local Progress'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );

    if (embedded) return SafeArea(child: body);
    return Scaffold(
      appBar: AppBar(title: const Text('My Progress')),
      body: SafeArea(child: body),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MetricCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
