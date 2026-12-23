class ProgressState {
  final Set<String> completedExperimentIds;
  final Map<String, dynamic> experimentFlags;

  const ProgressState({
    this.completedExperimentIds = const {},
    this.experimentFlags = const {},
  });

  ProgressState copyWith({
    Set<String>? completedExperimentIds,
    Map<String, dynamic>? experimentFlags,
  }) {
    return ProgressState(
      completedExperimentIds: completedExperimentIds ?? this.completedExperimentIds,
      experimentFlags: experimentFlags ?? this.experimentFlags,
    );
  }

  Map<String, dynamic> toJson() => {
        'completedExperimentIds': completedExperimentIds.toList(),
        'experimentFlags': experimentFlags,
      };

  factory ProgressState.fromJson(Map<String, dynamic> json) {
    final ids = (json['completedExperimentIds'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toSet();
    final flags = Map<String, dynamic>.from(
      (json['experimentFlags'] as Map?)?.map((k, v) => MapEntry(k.toString(), v)) ?? {},
    );
    return ProgressState(completedExperimentIds: ids, experimentFlags: flags);
  }
}
