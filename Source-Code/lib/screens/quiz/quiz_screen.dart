import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/quiz_data.dart';
import '../../models/quiz_result.dart';
import '../../state/app_state.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_title.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<String, int> _answers = {};
  bool _submitted = false;

  int get _score {
    int score = 0;
    for (final q in QuizData.questions) {
      if (_answers[q.id] == q.correctIndex) score++;
    }
    return score;
  }

  Future<void> _submit() async {
    if (_answers.length < QuizData.questions.length) {
      final remaining = QuizData.questions.length - _answers.length;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please answer the remaining $remaining question(s) before submitting.'),
        ),
      );
      return;
    }

    setState(() => _submitted = true);
    final total = QuizData.questions.length;
    final score = _score;
    final percent = (score / total * 100).round();

    final result = QuizResult(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      topic: 'VirtualLab Science Quiz',
      score: score,
      total: total,
      takenAt: DateTime.now(),
    );
    await context.read<AppState>().addQuizResult(result);

    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              percent >= 70 ? Icons.emoji_events_rounded : Icons.school_rounded,
              color: percent >= 70 ? Colors.amber.shade700 : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Quiz Complete!'),
          ],
        ),
        content: Text(
          'You scored $score / $total ($percent%).\n\n${_feedback(percent)}',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Review Answers'),
          ),
        ],
      ),
    );
  }

  String _feedback(int percent) {
    if (percent == 100) return 'Perfect score! You mastered every virtual experiment concept.';
    if (percent >= 75) return 'Great job! Read through the explanations below to aim for 100%.';
    if (percent >= 50) return 'Good effort! Revisit the experiments and try again to boost your score.';
    return 'Keep exploring! Try each simulator once more, read the explanations, and retake the quiz.';
  }

  void _retake() {
    setState(() {
      _answers.clear();
      _submitted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const questions = QuizData.questions;
    final scheme = Theme.of(context).colorScheme;
    final answeredRatio = questions.isEmpty ? 0.0 : _answers.length / questions.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz & Learning')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle(
              title: 'Test Your Science Skills',
              subtitle: 'Multiple-choice questions based on your virtual experiments.',
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _submitted ? 'Quiz Reviewed' : 'Questions Answered',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${_answers.length} / ${questions.length}',
                          style: TextStyle(fontWeight: FontWeight.w700, color: scheme.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(value: answeredRatio, minHeight: 8),
                    ),
                  ],
                ),
              ),
            ),
            if (_submitted) ...[
              const SizedBox(height: 8),
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Score: $_score / ${questions.length} (${(_score / questions.length * 100).round()}%)',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _feedback((_score / questions.length * 100).round()),
                        style: TextStyle(color: scheme.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            ...questions.asMap().entries.map((entry) {
              final index = entry.key;
              final q = entry.value;
              final selected = _answers[q.id];
              final isCorrect = selected == q.correctIndex;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chip(
                            label: Text(q.topic, style: const TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                          ),
                          const Spacer(),
                          if (_submitted)
                            Icon(
                              isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                              color: isCorrect ? Colors.green : Colors.red,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Q${index + 1}. ${q.question}',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      RadioGroup<int>(
                        groupValue: selected,
                        onChanged: (v) {
                          if (_submitted || v == null) return;
                          setState(() => _answers[q.id] = v);
                        },
                        child: Column(
                          children: List.generate(q.options.length, (i) {
                            final chosen = selected == i;
                            Color? tileColor;
                            IconData? statusIcon;
                            if (_submitted) {
                              if (i == q.correctIndex) {
                                tileColor = Colors.green.withValues(alpha: 0.14);
                                statusIcon = Icons.check_circle;
                              } else if (chosen && !isCorrect) {
                                tileColor = Colors.red.withValues(alpha: 0.12);
                                statusIcon = Icons.cancel;
                              }
                            }
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              decoration: BoxDecoration(
                                color: tileColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: chosen && !_submitted
                                      ? scheme.primary
                                      : Colors.transparent,
                                ),
                              ),
                              child: RadioListTile<int>(
                                value: i,
                                enabled: !_submitted,
                                title: Text(q.options[i]),
                                secondary: statusIcon == null
                                    ? null
                                    : Icon(
                                        statusIcon,
                                        color: i == q.correctIndex ? Colors.green : Colors.red,
                                      ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                              ),
                            );
                          }),
                        ),
                      ),
                      if (_submitted) ...[
                        const Divider(height: 18),
                        Text(
                          isCorrect
                              ? 'Correct!'
                              : 'Correct answer: ${q.options[q.correctIndex]}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isCorrect ? Colors.green.shade700 : Colors.red.shade700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(q.explanation),
                      ],
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            if (!_submitted)
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Submit Quiz'),
              )
            else
              OutlinedButton.icon(
                onPressed: _retake,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retake Quiz'),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
