import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/experiment.dart';
import '../../state/app_state.dart';

class StudentProgressScreen extends StatelessWidget {
  const StudentProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Progress')),
      body: const StudentProgressBody(),
    );
  }
}

class StudentProgressBody extends StatelessWidget {
  const StudentProgressBody({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset All Local Data?'),
        content: const Text(
          'This clears your profile, completed experiments, lab notes, quiz scores, and activity history from this phone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset All'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await context.read<AppState>().resetAllProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local data cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final exps = state.experiments;
    final physicsDone = exps.where((e) => e.category == 'Physics' && e.status == ExperimentStatus.completed).length;
    final physicsTotal = exps.where((e) => e.category == 'Physics').length;
    final chemDone = exps.where((e) => e.category == 'Chemistry' && e.status == ExperimentStatus.completed).length;
    final chemTotal = exps.where((e) => e.category == 'Chemistry').length;
    final bioDone = exps.where((e) => e.category == 'Biology' && e.status == ExperimentStatus.completed).length;
    final bioTotal = exps.where((e) => e.category == 'Biology').length;
    final bestPct = state.bestQuizResult?.percent.round() ?? 0;
    final badges = state.badges;
    final unlocked = badges.where((b) => b.unlocked).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Student Progress',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        Text(
                          '${state.studentAvatar} ${state.studentName} • ${state.studentGrade}',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(foregroundColor: AppTheme.dangerRed),
                    onPressed: () => _confirmReset(context),
                    child: const Text('Reset Data'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width >= 600 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.0,
                children: [
                  _MiniStat('Experiments', '${state.completedExperimentsCount}/${state.totalExperimentsCount}', '✅'),
                  _MiniStat('Mastery', '${(state.progressPercent * 100).round()}%', '📈'),
                  _MiniStat('Badges', '$unlocked/${badges.length}', '🏅'),
                  _MiniStat('Best Quiz', state.bestQuizResult != null ? '$bestPct%' : '—', '🧠'),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Subject Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      _ProgressRow('⚡ Physics (Circuits)', physicsDone, physicsTotal, AppTheme.primaryBlue),
                      _ProgressRow('🧪 Chemistry Reactions', chemDone, chemTotal, AppTheme.primaryPurple),
                      _ProgressRow('🌱 Biology (Plant Growth)', bioDone, bioTotal, AppTheme.successGreen),
                      _ProgressRow('🧠 Best Quiz Score', bestPct, 100, AppTheme.warningAmber, isPercent: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Achievement Badges', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: badges.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.sizeOf(context).width >= 600 ? 4 : 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (_, i) {
                  final b = badges[i];
                  return Opacity(
                    opacity: b.unlocked ? 1 : 0.48,
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: b.unlocked
                              ? LinearGradient(
                                  colors: [
                                    AppTheme.primaryBlue.withValues(alpha: 0.12),
                                    AppTheme.primaryPurple.withValues(alpha: 0.12),
                                  ],
                                )
                              : null,
                          border: b.unlocked ? Border.all(color: AppTheme.primaryPurple.withValues(alpha: 0.5)) : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(b.emoji, style: const TextStyle(fontSize: 28)),
                            const SizedBox(height: 6),
                            Text(b.title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            const SizedBox(height: 2),
                            Text(
                              b.description,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text('Recent Activity', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: state.activities.isEmpty
                      ? Text(
                          'No activity yet. Complete a lab or save a notebook observation to see it here!',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        )
                      : Column(
                          children: state.activities.take(10).map((a) {
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Text(a.emoji, style: const TextStyle(fontSize: 20)),
                              title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                              subtitle: Text(a.detail, style: const TextStyle(fontSize: 12)),
                            );
                          }).toList(),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value, this.emoji);
  final String label;
  final String value;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow(this.label, this.value, this.total, this.color, {this.isPercent = false});
  final String label;
  final int value;
  final int total;
  final Color color;
  final bool isPercent;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (value / total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              Text(isPercent ? '$value%' : '$value/$total', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: ratio, minHeight: 9, color: color),
          ),
        ],
      ),
    );
  }
}
