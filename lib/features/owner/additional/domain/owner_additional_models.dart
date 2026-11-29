class CareReminder {
  CareReminder({required this.id,required this.petId,required this.title,required this.category,required this.dueAt,this.repeat='Does not repeat',this.notes='',this.completed=false});
  final String id,petId,title,category,repeat,notes;
  final DateTime dueAt;
  final bool completed;
  CareReminder copyWith({bool? completed})=>CareReminder(id:id,petId:petId,title:title,category:category,dueAt:dueAt,repeat:repeat,notes:notes,completed:completed??this.completed);
}
class TrainingProgress {
  TrainingProgress({required this.id,required this.petId,required this.topic,required this.completedSteps,this.notes=''});
  final String id,petId,topic,notes;
  final int completedSteps;
}
class ShopProduct {
  const ShopProduct({required this.id,required this.name,required this.category,required this.description,required this.price,required this.species});
  final String id,name,category,description,species;
  final double price;
}
class EmergencyContact {
  EmergencyContact({required this.id,required this.name,required this.phone,required this.type,this.address='',this.notes=''});
  final String id,name,phone,type,address,notes;
}