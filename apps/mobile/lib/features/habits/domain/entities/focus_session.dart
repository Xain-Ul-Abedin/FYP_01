class FocusSession {
  final String id;
  final String sessionType; // 'pomodoro', 'deep_work', 'quick_break', 'long_break'
  final int durationMinutes;
  final int sparksEarned;
  final int xpEarned;
  final DateTime completedAt;
  final String notes;

  const FocusSession({
    required this.id,
    required this.sessionType,
    required this.durationMinutes,
    required this.sparksEarned,
    required this.xpEarned,
    required this.completedAt,
    this.notes = '',
  });

  factory FocusSession.fromDuration({
    required String sessionType,
    required int durationMinutes,
    String notes = '',
  }) {
    final sparks = durationMinutes >= 50 ? 50 : 25;
    final xp = durationMinutes >= 50 ? 100 : 50;
    return FocusSession(
      id: 'fs_${DateTime.now().millisecondsSinceEpoch}',
      sessionType: sessionType,
      durationMinutes: durationMinutes,
      sparksEarned: sparks,
      xpEarned: xp,
      completedAt: DateTime.now(),
      notes: notes,
    );
  }
}
