import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../data/experiment_data.dart';
import '../models/activity_entry.dart';
import '../models/experiment.dart';
import '../models/notebook_entry.dart';
import '../models/quiz_result.dart';
import '../services/storage_service.dart';

class AchievementBadge {
  final String emoji;
  final String title;
  final String description;
  final bool unlocked;

  const AchievementBadge({
    required this.emoji,
    required this.title,
    required this.description,
    required this.unlocked,
  });
}

class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;
  bool _loaded = false;
  String? _lastError;

  String _studentName = AppConstants.studentGreeting;
  String _studentGrade = 'Grade 7';
  String _studentAvatar = '🧪';
  bool _onboarded = false;
  ThemeMode _themeMode = ThemeMode.light;

  final Set<String> _completedExperimentIds = {};
  final List<NotebookEntry> _notebookEntries = [];
  final List<QuizResult> _quizResults = [];
  final List<ActivityEntry> _activities = [];
  final Map<String, dynamic> _flags = {};

  bool get isLoaded => _loaded;
  String? get lastError => _lastError;
  String get studentName => _studentName;
  String get studentGrade => _studentGrade;
  String get studentAvatar => _studentAvatar;
  bool get isOnboarded => _onboarded;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  List<NotebookEntry> get notebookEntries => List.unmodifiable(_notebookEntries);
  List<QuizResult> get quizResults => List.unmodifiable(_quizResults);
  List<ActivityEntry> get activities => List.unmodifiable(_activities);
  Map<String, dynamic> get flags => Map.unmodifiable(_flags);

  List<Experiment> get experiments {
    return ExperimentData.experiments.map((e) {
      final done = _completedExperimentIds.contains(e.id);
      final started = _flags['started_${e.id}'] == true;
      return e.copyWith(
        status: done
            ? ExperimentStatus.completed
            : (started ? ExperimentStatus.inProgress : ExperimentStatus.notStarted),
      );
    }).toList();
  }

  List<Experiment> get recentExperiments {
    final visited = experiments
        .where((e) => _flags['visited_${e.id}'] is String)
        .toList();
    visited.sort((a, b) {
      final ta = DateTime.tryParse(_flags['visited_${a.id}'] as String? ?? '') ?? DateTime(2000);
      final tb = DateTime.tryParse(_flags['visited_${b.id}'] as String? ?? '') ?? DateTime(2000);
      return tb.compareTo(ta);
    });
    return visited.take(3).toList();
  }

  int get completedExperimentsCount => _completedExperimentIds.length;
  int get totalExperimentsCount => ExperimentData.experiments.length;
  double get progressPercent =>
      totalExperimentsCount == 0 ? 0 : completedExperimentsCount / totalExperimentsCount;

  QuizResult? get latestQuizResult => _quizResults.isEmpty ? null : _quizResults.last;

  QuizResult? get bestQuizResult {
    if (_quizResults.isEmpty) return null;
    QuizResult best = _quizResults.first;
    for (final result in _quizResults.skip(1)) {
      if (result.percent > best.percent) best = result;
    }
    return best;
  }

  List<AchievementBadge> get badges => [
        AchievementBadge(
          emoji: '⚡',
          title: 'First Spark',
          description: 'Complete the Circuit Simulator',
          unlocked: _completedExperimentIds.contains('circuit'),
        ),
        AchievementBadge(
          emoji: '🫧',
          title: 'Bubble Chemist',
          description: 'Run Vinegar & Baking Soda lab',
          unlocked: _completedExperimentIds.contains('chem_vinegar'),
        ),
        AchievementBadge(
          emoji: '🌈',
          title: 'pH Detective',
          description: 'Test a sample on the pH scale',
          unlocked: _completedExperimentIds.contains('chem_indicator'),
        ),
        AchievementBadge(
          emoji: '🧂',
          title: 'Solution Expert',
          description: 'Complete the Dissolving lab',
          unlocked: _completedExperimentIds.contains('chem_dissolve'),
        ),
        AchievementBadge(
          emoji: '🌱',
          title: 'Green Thumb',
          description: 'Grow a healthy virtual plant',
          unlocked: _completedExperimentIds.contains('plant'),
        ),
        AchievementBadge(
          emoji: '📓',
          title: 'Diligent Scientist',
          description: 'Save at least 2 notebook notes',
          unlocked: _notebookEntries.length >= 2,
        ),
        AchievementBadge(
          emoji: '🧠',
          title: 'Quiz Whiz',
          description: 'Score 75%+ on any science quiz',
          unlocked: (bestQuizResult?.percent ?? 0) >= 75,
        ),
        AchievementBadge(
          emoji: '🏆',
          title: 'Lab Champion',
          description: 'Complete all 5 science labs',
          unlocked: completedExperimentsCount >= totalExperimentsCount,
        ),
      ];

  String exportNotesJson() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(_notebookEntries.map((e) => e.toJson()).toList());
  }

  Future<void> load() async {
    try {
      final data = await _storage.loadState();
      if (data != null) {
        _studentName = (data['studentName'] as String?)?.trim().isNotEmpty == true
            ? (data['studentName'] as String).trim()
            : AppConstants.studentGreeting;
        _studentGrade = (data['studentGrade'] as String?) ?? 'Grade 7';
        _studentAvatar = (data['studentAvatar'] as String?) ?? '🧪';
        _onboarded = data['onboarded'] == true;
        _themeMode = data['themeMode'] == 'dark' ? ThemeMode.dark : ThemeMode.light;

        _completedExperimentIds
          ..clear()
          ..addAll(
            ((data['completedExperimentIds'] as List<dynamic>?) ?? [])
                .map((e) => e.toString()),
          );
        _notebookEntries
          ..clear()
          ..addAll(
            ((data['notebookEntries'] as List<dynamic>?) ?? [])
                .whereType<Map>()
                .map((e) => NotebookEntry.fromJson(Map<String, dynamic>.from(e))),
          );
        _quizResults
          ..clear()
          ..addAll(
            ((data['quizResults'] as List<dynamic>?) ?? [])
                .whereType<Map>()
                .map((e) => QuizResult.fromJson(Map<String, dynamic>.from(e))),
          );
        _activities
          ..clear()
          ..addAll(
            ((data['activities'] as List<dynamic>?) ?? [])
                .whereType<Map>()
                .map((e) => ActivityEntry.fromJson(Map<String, dynamic>.from(e))),
          );
        _flags
          ..clear()
          ..addAll(Map<String, dynamic>.from((data['flags'] as Map?) ?? {}));
      }
      _lastError = null;
    } catch (_) {
      _lastError = 'Could not load saved data. Starting fresh.';
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<bool> _save() async {
    final ok = await _storage.saveState({
      'studentName': _studentName,
      'studentGrade': _studentGrade,
      'studentAvatar': _studentAvatar,
      'onboarded': _onboarded,
      'themeMode': _themeMode == ThemeMode.dark ? 'dark' : 'light',
      'completedExperimentIds': _completedExperimentIds.toList(),
      'notebookEntries': _notebookEntries.map((e) => e.toJson()).toList(),
      'quizResults': _quizResults.map((e) => e.toJson()).toList(),
      'activities': _activities.take(30).map((e) => e.toJson()).toList(),
      'flags': _flags,
    });
    _lastError = ok ? null : 'Could not save progress on this device.';
    return ok;
  }

  Future<void> updateProfile({
    required String name,
    required String grade,
    required String avatar,
    bool markOnboarded = true,
  }) async {
    final clean = name.trim();
    _studentName = clean.isEmpty ? AppConstants.studentGreeting : clean;
    _studentGrade = grade;
    _studentAvatar = avatar;
    final firstJoin = !_onboarded && markOnboarded;
    if (markOnboarded) _onboarded = true;
    if (firstJoin) {
      _activities.insert(
        0,
        ActivityEntry(
          title: 'Joined VirtualLab Jr.',
          detail: '$_studentName ($_studentGrade) started exploring!',
          emoji: '🎉',
          timestamp: DateTime.now(),
        ),
      );
    }
    await _save();
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await _save();
    notifyListeners();
  }

  Future<void> markExperimentStarted(String id) async {
    _flags['started_$id'] = true;
    _flags['visited_$id'] = DateTime.now().toIso8601String();
    await _save();
    notifyListeners();
  }

  Future<bool> markExperimentCompleted(String id, {String? label, String? emoji}) async {
    final isNew = _completedExperimentIds.add(id);
    _flags['started_$id'] = true;
    _flags['visited_$id'] = DateTime.now().toIso8601String();
    if (isNew) {
      _activities.insert(
        0,
        ActivityEntry(
          title: 'Completed ${label ?? id}',
          detail: 'Saved offline progress to this device.',
          emoji: emoji ?? '✅',
          timestamp: DateTime.now(),
        ),
      );
    }
    await _save();
    notifyListeners();
    return isNew;
  }

  Future<void> addNotebookEntry(NotebookEntry entry) async {
    _notebookEntries.insert(0, entry);
    _activities.insert(
      0,
      ActivityEntry(
        title: 'Saved Lab Observation',
        detail: entry.experimentName,
        emoji: '📓',
        timestamp: DateTime.now(),
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> updateNotebookEntry(NotebookEntry entry) async {
    final index = _notebookEntries.indexWhere((e) => e.id == entry.id);
    if (index == -1) return;
    _notebookEntries[index] = entry;
    _activities.insert(
      0,
      ActivityEntry(
        title: 'Updated Lab Note',
        detail: entry.experimentName,
        emoji: '✏️',
        timestamp: DateTime.now(),
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> deleteNotebookEntry(String id) async {
    _notebookEntries.removeWhere((e) => e.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> addQuizResult(QuizResult result) async {
    _quizResults.add(result);
    _activities.insert(
      0,
      ActivityEntry(
        title: 'Completed ${result.topic}',
        detail: 'Scored ${result.score}/${result.total} (${result.percent.round()}%)',
        emoji: '🏆',
        timestamp: DateTime.now(),
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> resetAllProgress() async {
    _studentName = AppConstants.studentGreeting;
    _studentGrade = 'Grade 7';
    _studentAvatar = '🧪';
    _onboarded = false;
    _completedExperimentIds.clear();
    _notebookEntries.clear();
    _quizResults.clear();
    _activities.clear();
    _flags.clear();
    _lastError = null;
    await _storage.clear();
    notifyListeners();
  }
}
