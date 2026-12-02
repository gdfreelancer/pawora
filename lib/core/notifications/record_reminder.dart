class RecordReminder {
  const RecordReminder({
    this.enabled = true,
    this.leadMinutes = 30,
    this.customAt,
  });

  final bool enabled;
  /// Null means the custom date/time is used.
  final int? leadMinutes;
  /// Exact local date/time selected by the user; takes precedence over lead time.
  final DateTime? customAt;

  DateTime scheduledAt(DateTime target) =>
      customAt ?? target.subtract(Duration(minutes: leadMinutes ?? 30));
}
