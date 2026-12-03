import 'package:flutter/foundation.dart';
import '../domain/pet_expense.dart';

class PetExpenseBudget {
  const PetExpenseBudget({required this.id, required this.amount, required this.month, this.petId});
  final String id;
  final double amount;
  final DateTime month;
  final String? petId;
}

class PetExpenseStore extends ChangeNotifier {
  PetExpenseStore._();
  static final instance = PetExpenseStore._();

  final List<PetExpense> _expenses = [];
  final List<PetExpenseBudget> _budgets = [];
  List<PetExpense> get expenses => List.unmodifiable(_expenses);
  List<PetExpenseBudget> get budgets => List.unmodifiable(_budgets);

  void saveBudget(PetExpenseBudget value) {
    final index = _budgets.indexWhere((b) => b.id == value.id);
    if (index < 0) { _budgets.add(value); } else { _budgets[index] = value; }
    notifyListeners();
  }
  void removeBudget(String id) { _budgets.removeWhere((b) => b.id == id); notifyListeners(); }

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
    final oldLength = _expenses.length + _budgets.length;
    _expenses.removeWhere((item) => item.petId == petId);
    _budgets.removeWhere((budget) => budget.petId == petId);
    if (_expenses.length + _budgets.length != oldLength) notifyListeners();
  }
}
