import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/notifications/reminder_notification_service.dart';
import '../domain/owner_additional_models.dart';

class OwnerAdditionalStore extends ChangeNotifier {
  OwnerAdditionalStore._();
  static final instance = OwnerAdditionalStore._();

  final List<CareReminder> _reminders = [];
  final List<TrainingProgress> _training = [];
  final List<EmergencyContact> _contacts = [];

  List<CareReminder> get reminders => List.unmodifiable(_reminders);
  List<TrainingProgress> get training => List.unmodifiable(_training);
  List<EmergencyContact> get contacts => List.unmodifiable(_contacts);

  void addReminder(CareReminder value) { _reminders.add(value); _syncReminder(value); notifyListeners(); }
  void toggleReminder(String id) {
    final index = _reminders.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _reminders[index] = _reminders[index].copyWith(completed: !_reminders[index].completed);
    final updated = _reminders[index];
    if (updated.completed) { unawaited(ReminderNotificationService.instance.cancel('owner-care-${id}')); } else { _syncReminder(updated); }
    notifyListeners();
  }
  void updateReminder(CareReminder value) { final i = _reminders.indexWhere((item) => item.id == value.id); if (i < 0) return; _reminders[i] = value; _syncReminder(value); notifyListeners(); }
  void removeReminder(String id) { _reminders.removeWhere((item) => item.id == id); unawaited(ReminderNotificationService.instance.cancel('owner-care-${id}')); notifyListeners(); }
  void snoozeReminder(String id, Duration duration) {
    final index = _reminders.indexWhere((item) => item.id == id);
    if (index < 0 || _reminders[index].completed) return;
    final updated = _reminders[index].copyWith(dueAt: DateTime.now().add(duration));
    _reminders[index] = updated; _syncReminder(updated); notifyListeners();
  }
  void _syncReminder(CareReminder value) {
    unawaited(ReminderNotificationService.instance.schedule(id: 'owner-care-${value.id}', title: value.title, body: '${value.category} reminder for your pet', scheduledAt: value.dueAt, enabled: !value.completed));
  }
  void saveTraining(TrainingProgress value) {
    final index = _training.indexWhere((item) => item.petId == value.petId && item.topic == value.topic);
    if (index < 0) {
      _training.add(value);
    } else {
      _training[index] = value;
    }
    notifyListeners();
  }
  void addContact(EmergencyContact value) { _contacts.add(value); notifyListeners(); }
  void updateContact(EmergencyContact value) { final i = _contacts.indexWhere((item) => item.id == value.id); if (i < 0) return; _contacts[i] = value; notifyListeners(); }
  void removeContact(String id) { _contacts.removeWhere((item) => item.id == id); notifyListeners(); }
  void removeTraining(String petId, String topic) { _training.removeWhere((item) => item.petId == petId && item.topic == topic); notifyListeners(); }
  /// Removes pet-specific reminders and training progress.
  /// Emergency contacts are intentionally not pet-scoped.
  void removePetRecords(String petId) {
    final before = _reminders.length + _training.length;
    for (final item in _reminders.where((item) => item.petId == petId)) { unawaited(ReminderNotificationService.instance.cancel('owner-care-${item.id}')); }
    _reminders.removeWhere((item) => item.petId == petId);
    _training.removeWhere((item) => item.petId == petId);
    final after = _reminders.length + _training.length;
    if (before != after) notifyListeners();
  }
}
