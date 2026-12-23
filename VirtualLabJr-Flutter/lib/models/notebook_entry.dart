class NotebookEntry {
  final String id;
  final String experimentName;
  final String category; // circuit | chemistry | plant | general
  final String observation;
  final String conclusion;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NotebookEntry({
    required this.id,
    required this.experimentName,
    this.category = 'general',
    required this.observation,
    required this.conclusion,
    required this.createdAt,
    required this.updatedAt,
  });

  NotebookEntry copyWith({
    String? experimentName,
    String? category,
    String? observation,
    String? conclusion,
    DateTime? updatedAt,
  }) {
    return NotebookEntry(
      id: id,
      experimentName: experimentName ?? this.experimentName,
      category: category ?? this.category,
      observation: observation ?? this.observation,
      conclusion: conclusion ?? this.conclusion,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'experimentName': experimentName,
        'category': category,
        'observation': observation,
        'conclusion': conclusion,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NotebookEntry.fromJson(Map<String, dynamic> json) {
    return NotebookEntry(
      id: json['id'] as String? ?? '',
      experimentName: json['experimentName'] as String? ?? '',
      category: json['category'] as String? ?? 'general',
      observation: json['observation'] as String? ?? '',
      conclusion: json['conclusion'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
