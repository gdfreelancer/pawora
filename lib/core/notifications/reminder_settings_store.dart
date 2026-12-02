import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReminderSettingsStore extends ChangeNotifier {
  ReminderSettingsStore._();
  static final instance = ReminderSettingsStore._();

  bool appointmentDefault = true;
  bool treatmentDefault = true;
  int defaultLeadMinutes = 30;
  List<int> preferredLeadTimes = [15, 30, 45, 60];
  Map<int, String> preferredLeadLabels = {};

  String labelFor(int minutes) => preferredLeadLabels[minutes] ?? _defaultLabel(minutes);

  String _defaultLabel(int minutes) {
    if (minutes < 60) return '$minutes minutes';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (rest == 0) return '$hours ${hours == 1 ? 'hour' : 'hours'}';
    return '$hours h $rest min';
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    appointmentDefault = prefs.getBool('reminder_appointment_default') ?? true;
    treatmentDefault = prefs.getBool('reminder_treatment_default') ?? true;
    defaultLeadMinutes = prefs.getInt('reminder_default_lead') ?? 30;
    preferredLeadTimes = (prefs.getStringList('reminder_preferred_leads') ?? ['15','30','45','60'])
        .map((value) => int.tryParse(value)).whereType<int>().where((v) => v > 0).toSet().toList()..sort();
    if (preferredLeadTimes.isEmpty) preferredLeadTimes = [15, 30, 45, 60];
    final savedLabels = prefs.getStringList('reminder_preferred_labels') ?? [];
    preferredLeadLabels = {
      for (var i = 0; i < preferredLeadTimes.length; i++)
        preferredLeadTimes[i]: i < savedLabels.length && savedLabels[i].trim().isNotEmpty
            ? savedLabels[i]
            : _defaultLabel(preferredLeadTimes[i]),
    };
    if (!preferredLeadTimes.contains(defaultLeadMinutes)) {
      defaultLeadMinutes = preferredLeadTimes.first;
    }
    notifyListeners();
  }

  Future<void> _savePreferredTimes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('reminder_preferred_leads', preferredLeadTimes.map((v) => v.toString()).toList());
    await prefs.setStringList('reminder_preferred_labels', preferredLeadTimes.map(labelFor).toList());
    await prefs.setInt('reminder_default_lead', defaultLeadMinutes);
  }

  Future<void> setAppointmentDefault(bool value) async {
    appointmentDefault = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminder_appointment_default', value);
    notifyListeners();
  }

  Future<void> setTreatmentDefault(bool value) async {
    treatmentDefault = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminder_treatment_default', value);
    notifyListeners();
  }

  Future<void> setDefaultLeadMinutes(int value) async {
    if (!preferredLeadTimes.contains(value)) return;
    defaultLeadMinutes = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminder_default_lead', value);
    notifyListeners();
  }

  Future<bool> addPreferredLeadTime(int value, {required String label}) async {
    if (value <= 0 || preferredLeadTimes.contains(value) || label.trim().isEmpty) return false;
    preferredLeadTimes = [...preferredLeadTimes, value]..sort();
    preferredLeadLabels[value] = label.trim();
    await _savePreferredTimes();
    notifyListeners();
    return true;
  }

  Future<bool> updatePreferredLeadTime(int oldValue, int newValue, {required String label}) async {
    if (!preferredLeadTimes.contains(oldValue) || newValue <= 0 || label.trim().isEmpty) return false;
    if (newValue != oldValue && preferredLeadTimes.contains(newValue)) return false;
    preferredLeadTimes = preferredLeadTimes.where((v) => v != oldValue).toList()..add(newValue);
    preferredLeadTimes.sort();
    preferredLeadLabels.remove(oldValue);
    preferredLeadLabels[newValue] = label.trim();
    if (defaultLeadMinutes == oldValue) defaultLeadMinutes = newValue;
    await _savePreferredTimes();
    notifyListeners();
    return true;
  }

  Future<void> removePreferredLeadTime(int value) async {
    if (preferredLeadTimes.length <= 1) return;
    preferredLeadTimes = preferredLeadTimes.where((v) => v != value).toList();
    preferredLeadLabels.remove(value);
    if (defaultLeadMinutes == value) defaultLeadMinutes = preferredLeadTimes.first;
    await _savePreferredTimes();
    notifyListeners();
  }
}
