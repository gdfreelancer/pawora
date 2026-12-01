import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PetAttributeKind { species, breed, color, sex }

extension PetAttributeKindLabel on PetAttributeKind {
  String get label => switch (this) {
    PetAttributeKind.species => 'Species',
    PetAttributeKind.breed => 'Breed',
    PetAttributeKind.color => 'Color',
    PetAttributeKind.sex => 'Sex',
  };
  String get storageKey => 'pawora_pet_${name}_options';
}

class PetAttributeCatalogStore extends ChangeNotifier {
  PetAttributeCatalogStore._() { _load(); }
  static final instance = PetAttributeCatalogStore._();

  final Map<PetAttributeKind, List<String>> _values = {
    PetAttributeKind.species: ['Dog', 'Cat', 'Horse', 'Other'],
    PetAttributeKind.breed: ['Labrador Retriever', 'Golden Retriever', 'German Shepherd', 'Persian', 'Siamese', 'Arabian', 'Thoroughbred', 'Mixed breed'],
    PetAttributeKind.color: ['Black', 'White', 'Brown', 'Golden', 'Grey', 'Cream', 'Black and white', 'Brown and white'],
    PetAttributeKind.sex: ['Not specified', 'Male', 'Female'],
  };
  int _mutationVersion = 0;

  List<String> options(PetAttributeKind kind) => List.unmodifiable(_values[kind]!);

  Future<void> _load() async {
    final version = _mutationVersion;
    final prefs = await SharedPreferences.getInstance();
    for (final kind in PetAttributeKind.values) {
      final saved = prefs.getStringList(kind.storageKey);
      if (_mutationVersion == version && saved != null && saved.isNotEmpty) {
        _values[kind]!..clear()..addAll(saved);
      }
    }
    notifyListeners();
  }

  Future<void> _persist(PetAttributeKind kind) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(kind.storageKey, _values[kind]!);
  }

  bool add(PetAttributeKind kind, String value) => _save(kind, value, null);
  bool update(PetAttributeKind kind, String oldValue, String value) => _save(kind, value, oldValue);

  bool _save(PetAttributeKind kind, String value, String? oldValue) {
    final name = value.trim();
    if (name.isEmpty) return false;
    final list = _values[kind]!;
    if (list.any((item) => item.toLowerCase() == name.toLowerCase() && item != oldValue)) return false;
    if (oldValue == null) {
      list.add(name);
    } else {
      final index = list.indexOf(oldValue);
      if (index < 0) return false;
      list[index] = name;
    }
    _mutationVersion++;
    notifyListeners();
    _persist(kind);
    return true;
  }

  void remove(PetAttributeKind kind, String value) {
    final list = _values[kind]!;
    if (list.length <= 1) return;
    list.remove(value);
    _mutationVersion++;
    notifyListeners();
    _persist(kind);
  }
}
