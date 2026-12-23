import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/responsive_body.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About VirtualLab Jr.')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 10),
            const Center(child: AppLogo(size: 104)),
            const SizedBox(height: 8),
            Text(
              AppConstants.appTagline,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            const _InfoCard(
              icon: Icons.info_outline_rounded,
              title: 'What is VirtualLab Jr.?',
              body:
                  'VirtualLab Jr. is an interactive virtual science laboratory built with Flutter and Dart for school students. It lets learners explore electricity, chemistry, and plant biology safely on their Android device without physical lab equipment.',
            ),
            const _InfoCard(
              icon: Icons.people_outline_rounded,
              title: 'Who is it for?',
              body:
                  'School students studying foundational science concepts, teachers demonstrating ideas in class, and curious young learners practicing safely at home.',
            ),
            const _InfoCard(
              icon: Icons.science_outlined,
              title: 'Included Modules',
              body:
                  '• Electrical Circuit Simulator (battery, wires, switch & glowing bulb)\n• Chemistry Reactions Lab (6 safe visual simulations & explanations)\n• Plant Growth Simulator (water, sunlight, stages & health meter)\n• Digital Lab Notebook (create, search, edit & delete offline notes)\n• Quiz & Learning Module (MCQ practice with instant explanations)\n• Student Progress Tracker (completion & quiz score history)',
            ),
            const _InfoCard(
              icon: Icons.health_and_safety_outlined,
              title: 'Safety Note',
              body:
                  'All experiments inside VirtualLab Jr. are educational simulations. Real-life science experiments should always be performed under the supervision of a teacher or adult with proper safety gear.',
            ),
            const _InfoCard(
              icon: Icons.offline_bolt_outlined,
              title: 'Offline Ready',
              body:
                  'All simulations, quizzes, progress stats, and notebook entries are stored locally on your device so learning continues even without an internet connection.',
            ),
            const SizedBox(height: 10),
            Text(
              'Version ${AppConstants.appVersion}  •  ID: ${AppConstants.packageId}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
