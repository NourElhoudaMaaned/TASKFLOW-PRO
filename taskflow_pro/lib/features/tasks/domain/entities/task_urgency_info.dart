class TaskUrgencyInfo {
  final int daysRemaining;
  final String urgency;

  const TaskUrgencyInfo({
    required this.daysRemaining,
    required this.urgency,
  });

  String get daysLabel {
    if (daysRemaining < 0) {
      final overdueDays = daysRemaining.abs();
      return overdueDays == 1
          ? 'Overdue by 1d'
          : 'Overdue by ${overdueDays}d';
    }
    if (daysRemaining == 0) {
      return 'Due today';
    }
    if (daysRemaining == 1) {
      return '1d left';
    }
    return '${daysRemaining}d left';
  }
}
