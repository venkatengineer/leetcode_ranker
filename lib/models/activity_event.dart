enum ActivityEventType {
  solvedSubmission,
  rankChange,
}

class ActivityEvent {
  const ActivityEvent({
    required this.id,
    required this.type,
    required this.username,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.accentTag,
    this.rankDelta,
  });

  final String id;
  final ActivityEventType type;
  final String username;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final String accentTag;
  final int? rankDelta;

  String formatRelativeTime({DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(timestamp);
    if (diff.inSeconds < 60) return 'JUST NOW';
    if (diff.inMinutes < 60) return '${diff.inMinutes}M AGO';
    if (diff.inHours < 24) return '${diff.inHours}H AGO';
    return '${diff.inDays}D AGO';
  }
}
