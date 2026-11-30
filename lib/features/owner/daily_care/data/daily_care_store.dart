import 'package:flutter/foundation.dart';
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
  void addGrooming(GroomingEntry value) { _grooming.add(value); notifyListeners(); }
  void updateGrooming(GroomingEntry value) { final i = _grooming.indexWhere((item) => item.id == value.id); if (i < 0) return; _grooming[i] = value; notifyListeners(); }
  void removeGrooming(String id) { _grooming.removeWhere((item) => item.id == id); notifyListeners(); }

  /// Removes all daily-care history belonging to a deleted pet.
  void removePetRecords(String petId) {
    final before = _meals.length + _activities.length + _grooming.length;
    _meals.removeWhere((item) => item.petId == petId);
    _activities.removeWhere((item) => item.petId == petId);
    _grooming.removeWhere((item) => item.petId == petId);
    final after = _meals.length + _activities.length + _grooming.length;
    if (before != after) notifyListeners();
  }
}
