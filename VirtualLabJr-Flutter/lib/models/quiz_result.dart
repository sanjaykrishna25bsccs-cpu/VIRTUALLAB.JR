class QuizResult {
  final String id;
  final String topic;
  final int score;
  final int total;
  final DateTime takenAt;

  const QuizResult({
    required this.id,
    required this.topic,
    required this.score,
    required this.total,
    required this.takenAt,
  });

  double get percent => total == 0 ? 0 : (score / total) * 100;

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic': topic,
        'score': score,
        'total': total,
        'takenAt': takenAt.toIso8601String(),
      };

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: json['id'] as String? ?? '',
      topic: json['topic'] as String? ?? 'General',
      score: (json['score'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      takenAt: DateTime.tryParse(json['takenAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
