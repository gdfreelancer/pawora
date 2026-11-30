import 'package:flutter/foundation.dart';
import '../domain/owner_additional_models.dart';

class OwnerAdditionalStore extends ChangeNotifier {
  OwnerAdditionalStore._();
  static final instance = OwnerAdditionalStore._();

  final List<CareReminder> _reminders = [];
  final List<TrainingProgress> _training = [];
  final List<EmergencyContact> _contacts = [];
  final Set<String> _wishlist = {};
  final Set<String> _cart = {};

  List<CareReminder> get reminders => List.unmodifiable(_reminders);
  List<TrainingProgress> get training => List.unmodifiable(_training);
  List<EmergencyContact> get contacts => List.unmodifiable(_contacts);
  Set<String> get wishlist => Set.unmodifiable(_wishlist);
  Set<String> get cart => Set.unmodifiable(_cart);

  void addReminder(CareReminder value) { _reminders.add(value); notifyListeners(); }
  void toggleReminder(String id) {
    final index = _reminders.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _reminders[index] = _reminders[index].copyWith(completed: !_reminders[index].completed);
    notifyListeners();
  }
  void updateReminder(CareReminder value) { final i = _reminders.indexWhere((item) => item.id == value.id); if (i < 0) return; _reminders[i] = value; notifyListeners(); }
  void removeReminder(String id) { _reminders.removeWhere((item) => item.id == id); notifyListeners(); }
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
  void toggleWishlist(String id) {
    _wishlist.contains(id) ? _wishlist.remove(id) : _wishlist.add(id);
    notifyListeners();
  }
  void toggleCart(String id) {
    _cart.contains(id) ? _cart.remove(id) : _cart.add(id);
    notifyListeners();
  }

  /// Removes pet-specific reminders and training progress.
  /// Emergency contacts and shop selections are intentionally not pet-scoped.
  void removePetRecords(String petId) {
    final before = _reminders.length + _training.length;
    _reminders.removeWhere((item) => item.petId == petId);
    _training.removeWhere((item) => item.petId == petId);
    final after = _reminders.length + _training.length;
    if (before != after) notifyListeners();
  }
}
