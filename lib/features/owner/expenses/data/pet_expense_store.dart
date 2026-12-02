import 'package:flutter/foundation.dart';
import '../domain/pet_expense.dart';

class PetExpenseStore extends ChangeNotifier {
  PetExpenseStore._();
  static final instance = PetExpenseStore._();

  final List<PetExpense> _expenses = [];
  List<PetExpense> get expenses => List.unmodifiable(_expenses);

  void add(PetExpense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void update(PetExpense expense) {
    final index = _expenses.indexWhere((item) => item.id == expense.id);
    if (index < 0) return;
    _expenses[index] = expense;
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void removePetExpenses(String petId) {
    final oldLength = _expenses.length;
    _expenses.removeWhere((item) => item.petId == petId);
    if (_expenses.length != oldLength) notifyListeners();
  }
}
