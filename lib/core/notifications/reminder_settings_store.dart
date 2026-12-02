import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReminderSettingsStore extends ChangeNotifier {
  ReminderSettingsStore._();
  static final instance = ReminderSettingsStore._();

  bool appointmentDefault = true;
  bool treatmentDefault = true;
  int defaultLeadMinutes = 30;
  List<int> preferredLeadTimes = [15, 30, 45, 60];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    appointmentDefault = prefs.getBool('reminder_appointment_default') ?? true;
    treatmentDefault = prefs.getBool('reminder_treatment_default') ?? true;
    defaultLeadMinutes = prefs.getInt('reminder_default_lead') ?? 30;
    preferredLeadTimes = (prefs.getStringList('reminder_preferred_leads') ?? ['15','30','45','60'])
        .map((value) => int.tryParse(value)).whereType<int>().where((v) => v > 0).toSet().toList()..sort();
    if (preferredLeadTimes.isEmpty) preferredLeadTimes = [15, 30, 45, 60];
    if (!preferredLeadTimes.contains(defaultLeadMinutes)) {
      defaultLeadMinutes = preferredLeadTimes.first;
    }
    notifyListeners();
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

  Future<bool> addPreferredLeadTime(int value) async {
    if (value <= 0 || preferredLeadTimes.contains(value)) return false;
    preferredLeadTimes = [...preferredLeadTimes, value]..sort();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('reminder_preferred_leads', preferredLeadTimes.map((v) => v.toString()).toList());
    notifyListeners();
    return true;
  }

  Future<void> removePreferredLeadTime(int value) async {
    if (preferredLeadTimes.length <= 1) return;
    preferredLeadTimes = preferredLeadTimes.where((v) => v != value).toList();
    if (defaultLeadMinutes == value) defaultLeadMinutes = preferredLeadTimes.first;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('reminder_preferred_leads', preferredLeadTimes.map((v) => v.toString()).toList());
    await prefs.setInt('reminder_default_lead', defaultLeadMinutes);
    notifyListeners();
  }
}
