import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/quiz_data.dart';
import '../../models/quiz_question.dart';
import '../../models/quiz_result.dart';
import '../../state/app_state.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Science Quiz')),
      body: const QuizBody(),
    );
  }
}

class QuizBody extends StatefulWidget {
  const QuizBody({super.key});

  @override
  State<QuizBody> createState() => _QuizBodyState();
}

class _AnswerRecord {
  final QuizQuestion question;
  final int chosenIndex;
  bool get isCorrect => chosenIndex == question.correctIndex;
  const _AnswerRecord(this.question, this.chosenIndex);
}

class _QuizBodyState extends State<QuizBody> {
  String _topic = 'All';
  List<QuizQuestion>? _activeQuestions;
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _finished = false;
  final List<_AnswerRecord> _records = [];

  void _startQuiz(String topic) {
    final pool = topic == 'All'
        ? QuizData.questions.toList()
        : QuizData.questions.where((q) => q.topic == topic).toList();
    setState(() {
      _topic = topic;
      _activeQuestions = pool;
      _index = 0;
      _score = 0;
      _selected = null;
      _finished = false;
      _records.clear();
    });
  }

  void _choose(int optIdx) {
    if (_selected != null || _activeQuestions == null) return;
    final q = _activeQuestions![_index];
    setState(() {
      _selected = optIdx;
      if (optIdx == q.correctIndex) _score += 1;
      _records.add(_AnswerRecord(q, optIdx));
    });
  }

  Future<void> _next() async {
    final questions = _activeQuestions!;
    if (_index + 1 >= questions.length) {
      setState(() => _finished = true);
      final now = DateTime.now();
      await context.read<AppState>().addQuizResult(
            QuizResult(
              id: 'quiz_${now.millisecondsSinceEpoch}',
              topic: _topic == 'All' ? 'Full Lab Quiz' : '$_topic Quiz',
              score: _score,
              total: questions.length,
              takenAt: now,
            ),
          );
    } else {
      setState(() {
        _index += 1;
        _selected = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final history = state.quizResults.reversed.toList();

    if (_activeQuestions == null) {
      final best = state.bestQuizResult;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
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
                            'Quiz & Learning Module',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          Text(
                            '12 experiment-based multiple-choice questions',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    if (best != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppTheme.successGreen.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Best ${best.percent.round()}%',
                          style: const TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text('🧠', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 10),
                        const Text(
                          'Ready to Test Your Science Skills?',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Choose a topic below. Instant explanations appear after every question!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            ('All', '🌟 Full Quiz (12)'),
                            ('Electricity', '⚡ Circuits (4)'),
                            ('Chemistry', '🧪 Chemistry (4)'),
                            ('Plants', '🌱 Plants (4)'),
                          ].map((item) {
                            return ChoiceChip(
                              label: Text(item.$2),
                              selected: _topic == item.$1,
                              onSelected: (_) => setState(() => _topic = item.$1),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: 220,
                          child: FilledButton(
                            onPressed: () => _startQuiz(_topic),
                            child: const Text('Start Quiz →'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (history.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text('Recent Attempts', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  ...history.take(5).map(
                        (h) => Card(
                          child: ListTile(
                            leading: Text(h.percent >= 75 ? '🥇' : h.percent >= 50 ? '🎯' : '📘', style: const TextStyle(fontSize: 22)),
                            title: Text(h.topic, style: const TextStyle(fontWeight: FontWeight.w800)),
                            subtitle: Text('${h.score}/${h.total} • ${h.takenAt.day}/${h.takenAt.month}/${h.takenAt.year}'),
                            trailing: Text(
                              '${h.percent.round()}%',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: h.percent >= 75 ? AppTheme.successGreen : AppTheme.warningAmber,
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    final questions = _activeQuestions!;
    if (_finished) {
      final pct = ((_score / questions.length) * 100).round();
      final msg = pct == 100
          ? 'Perfect Score! You are a VirtualLab Jr. Star Scientist!'
          : pct >= 75
              ? 'Awesome work! You really mastered these experiments.'
              : pct >= 50
                  ? 'Good effort! Replay a lab and try again to beat your score.'
                  : 'Keep exploring! Read the explanations below and retry.';
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        children: [
                          Container(
                            width: 112,
                            height: 112,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppTheme.brandGradient,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$pct%',
                                  style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                                ),
                                Text(
                                  '$_score/${questions.length}',
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text('Quiz Complete!', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 6),
                          Text(msg, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _startQuiz(_topic),
                                icon: const Icon(Icons.replay_rounded),
                                label: const Text('Retry Quiz'),
                              ),
                              OutlinedButton(
                                onPressed: () => setState(() => _activeQuestions = null),
                                child: const Text('Choose Topic'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Answer Review', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                ..._records.asMap().entries.map((entry) {
                  final i = entry.key;
                  final r = entry.value;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Q${i + 1}. ${r.question.question}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(
                            r.isCorrect
                                ? '✓ Your answer: ${r.question.options[r.chosenIndex]}'
                                : '✕ Your answer: ${r.question.options[r.chosenIndex]}\n✓ Correct: ${r.question.options[r.question.correctIndex]}',
                            style: TextStyle(
                              fontSize: 13,
                              color: r.isCorrect ? AppTheme.successGreen : AppTheme.dangerRed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('💡 ${r.question.explanation}', style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      );
    }

    final q = questions[_index];
    final progress = (_index + (_selected != null ? 1 : 0)) / questions.length;
    const letters = ['A', 'B', 'C', 'D'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Question ${_index + 1} of ${questions.length}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Score: $_score', style: const TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.w800)),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _activeQuestions = null),
                    child: const Text('Exit'),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: progress, minHeight: 8),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.accentCyan.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(q.topic.toUpperCase(), style: const TextStyle(color: AppTheme.accentCyan, fontSize: 11, fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(height: 12),
                      Text(q.question, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.35)),
                      const SizedBox(height: 16),
                      ...q.options.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final text = entry.value;
                        Color border = Theme.of(context).dividerColor.withValues(alpha: 0.35);
                        Color bg = Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3);
                        if (_selected != null) {
                          if (idx == q.correctIndex) {
                            border = AppTheme.successGreen;
                            bg = AppTheme.successGreen.withValues(alpha: 0.15);
                          } else if (idx == _selected) {
                            border = AppTheme.dangerRed;
                            bg = AppTheme.dangerRed.withValues(alpha: 0.15);
                          }
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _selected == null ? () => _choose(idx) : null,
                            child: Container(
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: border, width: 1.8),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: _selected != null && idx == q.correctIndex
                                        ? AppTheme.successGreen
                                        : _selected == idx
                                            ? AppTheme.dangerRed
                                            : Theme.of(context).colorScheme.surface,
                                    child: Text(
                                      letters[idx],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: (_selected != null && (idx == q.correctIndex || idx == _selected))
                                            ? Colors.white
                                            : Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      if (_selected != null) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (_selected == q.correctIndex ? AppTheme.successGreen : AppTheme.dangerRed).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_selected == q.correctIndex ? "✅ Correct! " : "❌ Not quite. "}${q.explanation}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton(
                            onPressed: _next,
                            child: Text(_index + 1 >= questions.length ? 'Finish & See Score →' : 'Next Question →'),
                          ),
                        ),
                      ],
                    ],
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
