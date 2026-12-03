import 'package:flutter/foundation.dart';
import '../../additional/data/owner_additional_store.dart';
import '../../daily_care/data/daily_care_store.dart';
import '../../health/data/health_store.dart';
import '../../expenses/data/pet_expense_store.dart';\nimport '../../daily_care/data/wellness_store.dart';
import '../domain/pet.dart';

class PetStore extends ChangeNotifier {
  PetStore._();
  static final instance = PetStore._();

  final List<Pet> _pets = [];
  List<Pet> get pets => List.unmodifiable(_pets);

  void add(Pet pet) {
    _pets.add(pet);
    notifyListeners();
  }

  void update(Pet pet) {
    final index = _pets.indexWhere((item) => item.id == pet.id);
    if (index < 0) return;
    _pets[index] = pet;
    notifyListeners();
  }

  void remove(String id) {
    final exists = _pets.any((pet) => pet.id == id);
    if (!exists) return;
    _pets.removeWhere((pet) => pet.id == id);

    // Keep the local data model consistent when a pet profile is deleted.
    HealthStore.instance.removePetRecords(id);
    DailyCareStore.instance.removePetRecords(id);
    OwnerAdditionalStore.instance.removePetRecords(id);
    PetExpenseStore.instance.removePetExpenses(id);\n    WellnessStore.instance.removePetRecords(id);
    notifyListeners();
  }
}
