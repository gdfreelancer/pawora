import 'package:flutter/foundation.dart';
import '../domain/pet_expense.dart';\n\nclass PetExpenseBudget {\n  const PetExpenseBudget({required this.id, required this.amount, required this.month, this.petId});\n  final String id;\n  final double amount;\n  final DateTime month;\n  final String? petId;\n}

class PetExpenseStore extends ChangeNotifier {
  PetExpenseStore._();
  static final instance = PetExpenseStore._();

  final List<PetExpense> _expenses = [];\n  final List<PetExpenseBudget> _budgets = [];
  List<PetExpense> get expenses => List.unmodifiable(_expenses);\n  List<PetExpenseBudget> get budgets => List.unmodifiable(_budgets);\n\n  void saveBudget(PetExpenseBudget value) {\n    final index = _budgets.indexWhere((b) => b.id == value.id);\n    if (index < 0) { _budgets.add(value); } else { _budgets[index] = value; }\n    notifyListeners();\n  }\n  void removeBudget(String id) { _budgets.removeWhere((b) => b.id == id); notifyListeners(); }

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
    _expenses.removeWhere((item) => item.petId == petId);\n    _budgets.removeWhere((budget) => budget.petId == petId);
    if (_expenses.length != oldLength) notifyListeners();
  }
}
