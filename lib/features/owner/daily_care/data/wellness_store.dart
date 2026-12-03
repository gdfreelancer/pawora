import 'package:flutter/foundation.dart';
import '../domain/wellness_entry.dart';

class WellnessStore extends ChangeNotifier {
  WellnessStore._();
  static final instance = WellnessStore._();
  final List<WellnessEntry> _entries = [];
  List<WellnessEntry> get entries => List.unmodifiable(_entries);
  void add(WellnessEntry value) { _entries.add(value); notifyListeners(); }
  void update(WellnessEntry value) { final i=_entries.indexWhere((e)=>e.id==value.id); if(i<0)return; _entries[i]=value; notifyListeners(); }
  void remove(String id) { _entries.removeWhere((e)=>e.id==id); notifyListeners(); }
  void removePetRecords(String petId) { final before=_entries.length; _entries.removeWhere((e)=>e.petId==petId); if(before!=_entries.length)notifyListeners(); }
}
