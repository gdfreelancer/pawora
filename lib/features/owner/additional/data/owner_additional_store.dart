import 'package:flutter/foundation.dart';
import '../domain/owner_additional_models.dart';

class OwnerAdditionalStore extends ChangeNotifier {
  OwnerAdditionalStore._();
  static final instance=OwnerAdditionalStore._();
  final List<CareReminder> _reminders=[];
  final List<TrainingProgress> _training=[];
  final List<EmergencyContact> _contacts=[];
  final Set<String> _wishlist={};
  final Set<String> _cart={};
  List<CareReminder> get reminders=>List.unmodifiable(_reminders);
  List<TrainingProgress> get training=>List.unmodifiable(_training);
  List<EmergencyContact> get contacts=>List.unmodifiable(_contacts);
  Set<String> get wishlist=>Set.unmodifiable(_wishlist);
  Set<String> get cart=>Set.unmodifiable(_cart);
  void addReminder(CareReminder e){_reminders.add(e);notifyListeners();}
  void toggleReminder(String id){final i=_reminders.indexWhere((e)=>e.id==id);if(i<0)return;_reminders[i]=_reminders[i].copyWith(completed:!_reminders[i].completed);notifyListeners();}
  void removeReminder(String id){_reminders.removeWhere((e)=>e.id==id);notifyListeners();}
  void saveTraining(TrainingProgress e){final i=_training.indexWhere((x)=>x.petId==e.petId&&x.topic==e.topic);if(i<0){_training.add(e);}else{_training[i]=e;}notifyListeners();}
  void addContact(EmergencyContact e){_contacts.add(e);notifyListeners();}
  void removeContact(String id){_contacts.removeWhere((e)=>e.id==id);notifyListeners();}
  void toggleWishlist(String id){_wishlist.contains(id)?_wishlist.remove(id):_wishlist.add(id);notifyListeners();}
  void toggleCart(String id){_cart.contains(id)?_cart.remove(id):_cart.add(id);notifyListeners();}
}