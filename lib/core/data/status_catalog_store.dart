import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatusCatalogStore extends ChangeNotifier {
  StatusCatalogStore._() { _load(); }
  static final instance = StatusCatalogStore._();

  final List<String> _appointment = ['Scheduled', 'Confirmed', 'Completed'];
  final List<String> _treatment = ['Active', 'In progress', 'Completed'];
  int _mutationVersion = 0;

  Future<void> _load() async {
    final versionAtStart = _mutationVersion;
    final preferences = await SharedPreferences.getInstance();
    final appointments = preferences.getStringList('pawora_appointment_statuses');
    final treatments = preferences.getStringList('pawora_treatment_statuses');
    if (_mutationVersion == versionAtStart && appointments != null && appointments.isNotEmpty) {
      _appointment..clear()..addAll(appointments);
    }
    if (_mutationVersion == versionAtStart && treatments != null && treatments.isNotEmpty) {
      _treatment..clear()..addAll(treatments);
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('pawora_appointment_statuses', _appointment);
    await preferences.setStringList('pawora_treatment_statuses', _treatment);
  }

  List<String> get appointmentStatuses => List.unmodifiable(_appointment);
  List<String> get treatmentStatuses => List.unmodifiable(_treatment);

  List<String> statuses(bool treatment) => treatment ? treatmentStatuses : appointmentStatuses;

  bool add(bool treatment, String value) => _mutate(treatment, value, null);
  bool update(bool treatment, String oldValue, String value) => _mutate(treatment, value, oldValue);

  bool _mutate(bool treatment, String value, String? oldValue) {
    final name = value.trim();
    if (name.isEmpty) return false;
    final list = treatment ? _treatment : _appointment;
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
    _persist();
    return true;
  }

  void remove(bool treatment, String value) {
    final list = treatment ? _treatment : _appointment;
    if (list.length <= 1) return;
    list.remove(value);
    _mutationVersion++;
    notifyListeners();
    _persist();
  }
}
