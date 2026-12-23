import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/experiment.dart';
import '../../state/app_state.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_title.dart';
import '../experiments/experiments_screen.dart';
import '../notebook/digital_lab_notebook_screen.dart';
import '../progress/student_progress_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _index = 0;

  void _goToTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardTab(onOpenTab: _goToTab),
      const ExperimentsScreen(embedded: true),
      const DigitalLabNotebookScreen(embedded: true),
      const StudentProgressScreen(embedded: true),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.science_outlined),
            selectedIcon: Icon(Icons.science_rounded),
            label: 'Experiments',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Notebook',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final ValueChanged<int> onOpenTab;
  const _DashboardTab({required this.onOpenTab});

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
        return 'Done';
      case ExperimentStatus.inProgress:
        return 'Started';
      case ExperimentStatus.notStarted:
        return 'New';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final experiments = state.experiments;
    final completed = state.completedExperimentsCount;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.lastError != null)
              Card(
                color: scheme.errorContainer,
                child: ListTile(
                  leading: Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
                  title: Text(
                    state.lastError!,
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.close, color: scheme.onErrorContainer),
                    onPressed: state.clearError,
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    scheme.primary,
                    const Color(0xFF00B4A2),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.studentGreeting,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppConstants.appTagline,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: scheme.primary,
                          ),
                          onPressed: () => onOpenTab(1),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Start Lab'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const AppLogo(size: 74, showText: false),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Experiments',
                    value: '${experiments.length}',
                    icon: Icons.science_rounded,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Completed',
                    value: '$completed',
                    icon: Icons.check_circle_rounded,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Notes',
                    value: '${state.notebookEntries.length}',
                    icon: Icons.menu_book_rounded,
                    color: AppTheme.tertiaryIndigo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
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
                          'Learning Progress',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${(state.progressPercent * 100).round()}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: state.progressPercent,
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      completed == experiments.length && experiments.isNotEmpty
                          ? 'You completed all virtual experiments! Try the Quiz next.'
                          : '$completed of ${experiments.length} experiments completed.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            SectionTitle(
              title: 'Available Experiments',
              subtitle: 'Tap any lab to start exploring',
              trailing: TextButton(
                onPressed: () => onOpenTab(1),
                child: const Text('See all'),
              ),
            ),
            ...experiments.map((e) {
              final accent = _accentFor(e);
              final statusColor = _statusColor(e.status);
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: accent.withValues(alpha: 0.14),
                    child: Icon(_iconFor(e), color: accent),
                  ),
                  title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(e.category),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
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
                  onTap: () async {
                    await context.read<AppState>().markExperimentStarted(e.id);
                    if (context.mounted) Navigator.pushNamed(context, e.route);
                  },
                ),
              );
            }),
            const SectionTitle(
              title: 'Quick Actions',
              subtitle: 'Jump right into any module',
            ),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.5,
              children: [
                _QuickTile(
                  icon: Icons.quiz_rounded,
                  color: AppTheme.secondaryAmber,
                  label: 'Take Quiz',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.quiz),
                ),
                _QuickTile(
                  icon: Icons.menu_book_rounded,
                  color: AppTheme.tertiaryIndigo,
                  label: 'Lab Notebook',
                  onTap: () => onOpenTab(2),
                ),
                _QuickTile(
                  icon: Icons.insights_rounded,
                  color: AppTheme.biologyColor,
                  label: 'My Progress',
                  onTap: () => onOpenTab(3),
                ),
                _QuickTile(
                  icon: Icons.info_rounded,
                  color: AppTheme.primaryTeal,
                  label: 'About App',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.about),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: color.withValues(alpha: 0.14),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
