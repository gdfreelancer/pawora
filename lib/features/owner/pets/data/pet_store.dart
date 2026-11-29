import 'package:flutter/foundation.dart';
import '../domain/pet.dart';

class PetStore extends ChangeNotifier {
  PetStore._();
  static final PetStore instance = PetStore._();

  final List<Pet> _pets = [];
  List<Pet> get pets => List.unmodifiable(_pets);

  void add(Pet pet) {
    _pets.add(pet);
    notifyListeners();
  }

  void update(Pet pet) {
    final index = _pets.indexWhere((item) => item.id == pet.id);
    if (index == -1) return;
    _pets[index] = pet;
    notifyListeners();
  }

  void remove(String id) {
    _pets.removeWhere((pet) => pet.id == id);
    notifyListeners();
  }
}
