import 'package:flutter/foundation.dart';
import '../domain/daily_care_models.dart';
class DailyCareStore extends ChangeNotifier {
 DailyCareStore._(); static final instance=DailyCareStore._();
 final List<MealEntry> _meals=[]; final List<ActivityEntry> _activities=[]; final List<GroomingEntry> _grooming=[];
 List<MealEntry> get meals=>List.unmodifiable(_meals); List<ActivityEntry> get activities=>List.unmodifiable(_activities); List<GroomingEntry> get grooming=>List.unmodifiable(_grooming);
 void addMeal(MealEntry e){_meals.add(e);notifyListeners();}
 void addActivity(ActivityEntry e){_activities.add(e);notifyListeners();}
 void addGrooming(GroomingEntry e){_grooming.add(e);notifyListeners();}
}