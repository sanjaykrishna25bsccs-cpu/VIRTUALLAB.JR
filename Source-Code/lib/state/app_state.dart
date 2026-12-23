import 'package:flutter/foundation.dart';
import '../data/experiment_data.dart';
import '../models/experiment.dart';
import '../models/notebook_entry.dart';
import '../models/quiz_result.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;
  bool _loaded = false;
  String? _lastError;
  final Set<String> _completedExperimentIds = {};
  final List<NotebookEntry> _notebookEntries = [];
  final List<QuizResult> _quizResults = [];
  final Map<String, dynamic> _flags = {};

  bool get isLoaded => _loaded;
  String? get lastError => _lastError;
  List<NotebookEntry> get notebookEntries => List.unmodifiable(_notebookEntries);
  List<QuizResult> get quizResults => List.unmodifiable(_quizResults);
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

  int get completedExperimentsCount => _completedExperimentIds.length;
  int get inProgressExperimentsCount => experiments
      .where((e) => e.status == ExperimentStatus.inProgress)
      .length;
  int get totalExperimentsCount => ExperimentData.experiments.length;
  double get progressPercent =>
      totalExperimentsCount == 0 ? 0 : completedExperimentsCount / totalExperimentsCount;

  QuizResult? get latestQuizResult => _quizResults.isEmpty ? null : _quizResults.last;

  QuizResult? get bestQuizResult {
    if (_quizResults.isEmpty) return null;
    QuizResult best = _quizResults.first;
    for (final result in _quizResults.skip(1)) {
      if (result.percent > best.percent) {
        best = result;
      }
    }
    return best;
  }

  double get averageQuizPercent {
    if (_quizResults.isEmpty) return 0;
    final sum = _quizResults.fold<double>(0, (acc, r) => acc + r.percent);
    return sum / _quizResults.length;
  }

  void clearError() {
    if (_lastError == null) return;
    _lastError = null;
    notifyListeners();
  }

  Future<void> load() async {
    try {
      final data = await _storage.loadState();
      if (data != null) {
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
      'completedExperimentIds': _completedExperimentIds.toList(),
      'notebookEntries': _notebookEntries.map((e) => e.toJson()).toList(),
      'quizResults': _quizResults.map((e) => e.toJson()).toList(),
      'flags': _flags,
    });
    _lastError = ok ? null : 'Could not save progress on this device.';
    return ok;
  }

  Future<void> markExperimentStarted(String id) async {
    if (_flags['started_$id'] == true) return;
    _flags['started_$id'] = true;
    await _save();
    notifyListeners();
  }

  /// Returns `true` if the experiment transitioned to completed for the first time.
  Future<bool> markExperimentCompleted(String id) async {
    final isNew = _completedExperimentIds.add(id);
    _flags['started_$id'] = true;
    await _save();
    notifyListeners();
    return isNew;
  }

  Future<void> setFlag(String key, dynamic value) async {
    _flags[key] = value;
    await _save();
    notifyListeners();
  }

  T? getFlag<T>(String key) {
    final v = _flags[key];
    if (v is T) return v;
    return null;
  }

  Future<void> addNotebookEntry(NotebookEntry entry) async {
    _notebookEntries.insert(0, entry);
    await _save();
    notifyListeners();
  }

  Future<void> updateNotebookEntry(NotebookEntry entry) async {
    final index = _notebookEntries.indexWhere((e) => e.id == entry.id);
    if (index == -1) return;
    _notebookEntries[index] = entry;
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
    await _save();
    notifyListeners();
  }

  Future<void> resetAllProgress() async {
    _completedExperimentIds.clear();
    _notebookEntries.clear();
    _quizResults.clear();
    _flags.clear();
    _lastError = null;
    await _storage.clear();
    notifyListeners();
  }
}
