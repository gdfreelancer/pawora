import 'dart:async';\nimport 'package:flutter/foundation.dart';\nimport '../../../../core/notifications/reminder_notification_service.dart';
import '../domain/daily_care_models.dart';

class DailyCareStore extends ChangeNotifier {
  DailyCareStore._();
  static final instance = DailyCareStore._();

  final List<MealEntry> _meals = [];
  final List<ActivityEntry> _activities = [];
  final List<GroomingEntry> _grooming = [];

  List<MealEntry> get meals => List.unmodifiable(_meals);
  List<ActivityEntry> get activities => List.unmodifiable(_activities);
  List<GroomingEntry> get grooming => List.unmodifiable(_grooming);

  void addMeal(MealEntry value) { _meals.add(value); notifyListeners(); }
  void updateMeal(MealEntry value) { final i = _meals.indexWhere((item) => item.id == value.id); if (i < 0) return; _meals[i] = value; notifyListeners(); }
  void removeMeal(String id) { _meals.removeWhere((item) => item.id == id); notifyListeners(); }
  void addActivity(ActivityEntry value) { _activities.add(value); notifyListeners(); }
  void updateActivity(ActivityEntry value) { final i = _activities.indexWhere((item) => item.id == value.id); if (i < 0) return; _activities[i] = value; notifyListeners(); }
  void removeActivity(String id) { _activities.removeWhere((item) => item.id == id); notifyListeners(); }
  void addGrooming(GroomingEntry value) { _grooming.add(value); _syncGroomingReminder(value); notifyListeners(); }
  void updateGrooming(GroomingEntry value) { final i = _grooming.indexWhere((item) => item.id == value.id); if (i < 0) return; _grooming[i] = value; _syncGroomingReminder(value); notifyListeners(); }
  void removeGrooming(String id) { _grooming.removeWhere((item) => item.id == id); unawaited(ReminderNotificationService.instance.cancel('owner-grooming-${id}')); notifyListeners(); }

  void _syncGroomingReminder(GroomingEntry value) {\n    final due = value.nextDue;\n    final scheduledAt = due == null ? DateTime.now() : DateTime(due.year, due.month, due.day, 9);\n    unawaited(ReminderNotificationService.instance.schedule(id: 'owner-grooming-${value.id}', title: 'Grooming due: ${value.service}', body: 'A grooming service is due for your pet.', scheduledAt: scheduledAt, enabled: due != null));\n  }\n\n  /// Removes all daily-care history belonging to a deleted pet.
  void removePetRecords(String petId) {
    final before = _meals.length + _activities.length + _grooming.length;
    _meals.removeWhere((item) => item.petId == petId);
    _activities.removeWhere((item) => item.petId == petId);
    for (final item in _grooming.where((item) => item.petId == petId)) { unawaited(ReminderNotificationService.instance.cancel('owner-grooming-${item.id}')); }\n    _grooming.removeWhere((item) => item.petId == petId);
    final after = _meals.length + _activities.length + _grooming.length;
    if (before != after) notifyListeners();
  }
}
