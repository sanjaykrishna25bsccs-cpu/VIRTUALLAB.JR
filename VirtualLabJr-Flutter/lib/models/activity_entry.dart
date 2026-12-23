class ActivityEntry {
  final String title;
  final String detail;
  final String emoji;
  final DateTime timestamp;

  const ActivityEntry({
    required this.title,
    required this.detail,
    required this.emoji,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'detail': detail,
        'emoji': emoji,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ActivityEntry.fromJson(Map<String, dynamic> json) {
    return ActivityEntry(
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '✨',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
