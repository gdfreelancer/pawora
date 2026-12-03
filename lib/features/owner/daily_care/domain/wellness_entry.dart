class WellnessEntry {
  WellnessEntry({required this.id, required this.petId, required this.date, required this.waterMl, required this.mood, required this.appetite, this.behavior = '', this.notes = ''});
  final String id, petId, mood, appetite, behavior, notes;
  final DateTime date;
  final int waterMl;
}
