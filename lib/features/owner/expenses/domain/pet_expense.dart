class PetExpense {
  PetExpense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.petId,
    this.paymentMethod = 'Cash',
    this.vendor = '',
    this.notes = '',\n    this.recurrence = 'Does not repeat',
  });

  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final String? petId;
  final String paymentMethod;
  final String vendor;
  final String notes;\n  final String recurrence;
}
