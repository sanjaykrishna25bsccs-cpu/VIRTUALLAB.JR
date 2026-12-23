import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../models/experiment.dart';
import '../../state/app_state.dart';
import '../../widgets/profile_dialog.dart';
import '../experiments/experiments_screen.dart';
import '../notebook/digital_lab_notebook_screen.dart';
import '../progress/student_progress_screen.dart';
import '../quiz/quiz_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _currentIndex = 0;
  bool _checkedOnboarding = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_checkedOnboarding) {
      _checkedOnboarding = true;
      final state = context.read<AppState>();
      if (!state.isOnboarded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) StudentProfileDialog.show(context, isWelcome: true);
        });
      }
    }
  }

  static const _titles = [
    'VirtualLab Jr.',
    'Experiments',
    'Lab Notebook',
    'Science Quiz',
    'My Progress',
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final body = IndexedStack(
      index: _currentIndex,
      children: [
        _DashboardTab(
          onSwitchTab: (i) => setState(() => _currentIndex = i),
        ),
        const ExperimentsBody(),
        const DigitalLabNotebookBody(),
        const QuizBody(),
        const StudentProgressBody(),
      ],
    );

    final destinations = const [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.science_outlined),
        selectedIcon: Icon(Icons.science_rounded),
        label: 'Labs',
      ),
      NavigationDestination(
        icon: Icon(Icons.menu_book_outlined),
        selectedIcon: Icon(Icons.menu_book_rounded),
        label: 'Notebook',
      ),
      NavigationDestination(
        icon: Icon(Icons.quiz_outlined),
        selectedIcon: Icon(Icons.quiz_rounded),
        label: 'Quiz',
      ),
      NavigationDestination(
        icon: Icon(Icons.insights_outlined),
        selectedIcon: Icon(Icons.insights_rounded),
        label: 'Progress',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset('assets/images/app_logo.png', width: 32, height: 32),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _titles[_currentIndex],
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.successGreen.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.offline_pin_rounded, size: 14, color: AppTheme.successGreen),
                SizedBox(width: 4),
                Text(
                  'Offline',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.successGreen,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: state.isDarkMode ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: state.toggleTheme,
            icon: Icon(state.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
          ),
          IconButton(
            tooltip: 'About VirtualLab Jr.',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.about),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (i) => setState(() => _currentIndex = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: destinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: d.icon,
                          selectedIcon: d.selectedIcon,
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) => setState(() => _currentIndex = i),
              destinations: destinations,
            ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pct = (state.progressPercent * 100).round();
    final recent = state.recentExperiments;
    final bestQuiz = state.bestQuizResult;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '🎓 ${state.studentGrade} • Standalone App',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${_greeting()}, ${state.studentName}!',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Perform safe, interactive physics, chemistry, and biology experiments offline.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => StudentProfileDialog.show(context),
                          child: Container(
                            width: 54,
                            height: 54,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 2),
                            ),
                            child: Text(state.studentAvatar, style: const TextStyle(fontSize: 26)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 54,
                            height: 54,
                            child: CustomPaint(
                              painter: _ProgressRingPainter(progress: state.progressPercent),
                              child: Center(
                                child: Text(
                                  '$pct%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Progress: ${state.completedExperimentsCount} of ${state.totalExperimentsCount} Completed',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  pct == 100
                                      ? 'You completed every lab! Try the quiz to beat your score.'
                                      : 'Explore labs and record observations to earn badges.',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.88),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => onSwitchTab(4),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                            ),
                            child: const Text('Details'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stats Grid
              GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width >= 600 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.05,
                children: [
                  _StatCard(emoji: '🔬', value: '${state.totalExperimentsCount}', label: 'Available Labs', tint: AppTheme.primaryBlue),
                  _StatCard(emoji: '✅', value: '${state.completedExperimentsCount}', label: 'Completed', tint: AppTheme.successGreen),
                  _StatCard(emoji: '📓', value: '${state.notebookEntries.length}', label: 'Lab Notes', tint: AppTheme.primaryPurple),
                  _StatCard(emoji: '🏆', value: bestQuiz != null ? '${bestQuiz.percent.round()}%' : '—', label: 'Best Quiz', tint: AppTheme.accentCyan),
                ],
              ),
              const SizedBox(height: 20),

              // Quick Access Header
              Row(
                children: [
                  const Expanded(
                    child: Text('Quick Lab Access', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  TextButton(
                    onPressed: () => onSwitchTab(1),
                    child: const Text('All Labs →'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width >= 600 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.32,
                children: [
                  _QuickTile(
                    emoji: '⚡',
                    title: 'Circuits',
                    subtitle: 'Build & switch ON',
                    gradient: AppTheme.physicsGradient,
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.circuit),
                  ),
                  _QuickTile(
                    emoji: '🧪',
                    title: 'Chemistry',
                    subtitle: '3 safe reactions',
                    gradient: AppTheme.chemistryGradient,
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.chemistry, arguments: 0),
                  ),
                  _QuickTile(
                    emoji: '🌱',
                    title: 'Plant Growth',
                    subtitle: 'Water & sunlight',
                    gradient: AppTheme.biologyGradient,
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.plant),
                  ),
                  _QuickTile(
                    emoji: '🧠',
                    title: 'Science Quiz',
                    subtitle: '12 MCQs ready',
                    gradient: AppTheme.quizGradient,
                    onTap: () => onSwitchTab(3),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Recently Accessed
              Row(
                children: [
                  const Expanded(
                    child: Text('Recently Accessed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  TextButton(
                    onPressed: () => onSwitchTab(2),
                    child: const Text('Notebook →'),
                  ),
                ],
              ),
              if (recent.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Center(
                      child: Column(
                        children: [
                          const Text('🧭', style: TextStyle(fontSize: 36)),
                          const SizedBox(height: 8),
                          const Text('Start Your First Experiment', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(
                            'Tap any lab tile above to begin tracking your progress offline.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () => onSwitchTab(1),
                            child: const Text('Browse Experiments'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ...recent.map((exp) => _RecentExperimentTile(experiment: exp)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.emoji, required this.value, required this.label, required this.tint});

  final String emoji;
  final String value;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, height: 1.1)),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                  Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 11.5)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentExperimentTile extends StatelessWidget {
  const _RecentExperimentTile({required this.experiment});

  final Experiment experiment;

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
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        leading: CircleAvatar(
          backgroundColor: (experiment.category == 'Physics'
                  ? AppTheme.physicsColor
                  : experiment.category == 'Chemistry'
                      ? AppTheme.chemistryColor
                      : AppTheme.biologyColor)
              .withValues(alpha: 0.14),
          child: Icon(
            _icon(),
            color: experiment.category == 'Physics'
                ? AppTheme.physicsColor
                : experiment.category == 'Chemistry'
                    ? AppTheme.chemistryColor
                    : AppTheme.biologyColor,
          ),
        ),
        title: Text(experiment.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        subtitle: Text('${experiment.category} • ${experiment.duration}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: (done ? AppTheme.successGreen : AppTheme.primaryBlue).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            done ? '✓ Done' : 'Open',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: done ? AppTheme.successGreen : AppTheme.primaryBlue,
            ),
          ),
        ),
        onTap: () => Navigator.of(context).pushNamed(
          experiment.route,
          arguments: experiment.chemTabIndex,
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  _ProgressRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - 6) / 2;
    final bg = Paint()
      ..color = Colors.white.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    final fg = Paint()
      ..color = const Color(0xFF67E8F9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bg);
    final sweep = (progress.clamp(0, 1)) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter old) => old.progress != progress;
}
