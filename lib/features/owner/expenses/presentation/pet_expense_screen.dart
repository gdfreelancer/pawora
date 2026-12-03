import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_date_field.dart';
import '../../../../core/widgets/app_record_actions.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../pets/data/pet_store.dart';
import '../../pets/domain/pet.dart';
import '../../profile/data/owner_profile_store.dart';
import '../data/pet_expense_store.dart';
import '../domain/pet_expense.dart';
import 'pet_expense_budget_screen.dart';

class PetExpenseScreen extends StatefulWidget {
  const PetExpenseScreen({super.key});

  @override
  State<PetExpenseScreen> createState() => _PetExpenseScreenState();
}

class _PetExpenseScreenState extends State<PetExpenseScreen> {
  String _petFilter = 'all';
  String _categoryFilter = 'all';
  String _paymentFilter = 'all';
  bool _newestFirst = true;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([PetExpenseStore.instance, PetStore.instance, OwnerProfileStore.instance]),
    builder: (context, _) {
      final pets = PetStore.instance.pets;
      final expenses = [...PetExpenseStore.instance.expenses];
      final categories = expenses.map((e) => e.category).toSet().toList()..sort();
      final categoryOptions = ['all', ...categories];
      const paymentOptions = ['all', 'Cash', 'Card', 'UPI', 'Bank transfer', 'Other'];
      if (!categoryOptions.contains(_categoryFilter)) _categoryFilter = 'all';
      final filtered = expenses.where((expense) =>
        (_petFilter == 'all' || expense.petId == _petFilter) &&
        (_categoryFilter == 'all' || expense.category == _categoryFilter) &&
        (_paymentFilter == 'all' || expense.paymentMethod == _paymentFilter)).toList()
        ..sort((a, b) => _newestFirst ? b.date.compareTo(a.date) : a.date.compareTo(b.date));
      final now = DateTime.now();
      final monthExpenses = filtered.where((expense) =>
        expense.date.year == now.year && expense.date.month == now.month).toList();
      final monthTotal = monthExpenses.fold<double>(0, (sum, item) => sum + item.amount);
      final overallTotal = filtered.fold<double>(0, (sum, item) => sum + item.amount);
      final petOptions = ['all', ...pets.map((pet) => pet.id)];
      if (!petOptions.contains(_petFilter)) _petFilter = 'all';

      return Scaffold(
        appBar: AppBar(title: const Text('Pet expenses')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: pets.isEmpty ? null : () => _openForm(context, pets),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(LucideIcons.plus),
          label: const Text('Add expense'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 110),
          children: [
            const Text('Keep track of the cost of caring for your pets.',
              style: TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: AppSpacing.md),
            AppSelectField<String>(
              label: 'Filter expenses by pet',
              value: _petFilter,
              items: petOptions,
              itemLabel: (id) => id == 'all'
                ? 'All pets'
                : pets.firstWhere((pet) => pet.id == id).name,
              onChanged: (value) => setState(() => _petFilter = value),
              leading: const Icon(LucideIcons.pawPrint, color: AppColors.primary, size: 18),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              Expanded(child: AppSelectField<String>(label: 'Category', value: _categoryFilter, items: categoryOptions, itemLabel: (v) => v == 'all' ? 'All categories' : v, onChanged: (v) => setState(() => _categoryFilter = v))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: AppSelectField<String>(label: 'Payment', value: _paymentFilter, items: paymentOptions, itemLabel: (v) => v == 'all' ? 'All methods' : v, onChanged: (v) => setState(() => _paymentFilter = v))),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PetExpenseBudgetScreen())), icon: const Icon(LucideIcons.chartBar, size: 17), label: const Text('Monthly budgets'))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: OutlinedButton.icon(onPressed: () => setState(() => _newestFirst = !_newestFirst), icon: const Icon(LucideIcons.calendarDays, size: 17), label: Text(_newestFirst ? 'Newest first' : 'Oldest first'))),
            ]),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: _summaryCard('This month', monthTotal, LucideIcons.calendarDays, AppColors.primary)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _summaryCard('All recorded', overallTotal, LucideIcons.wallet, AppColors.secondary)),
            ]),
            const SizedBox(height: AppSpacing.md),
            if (monthExpenses.isNotEmpty) _categoryBreakdown(monthExpenses),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(child: Text('Expense history',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
              Text('${filtered.length} records',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ]),
            const SizedBox(height: AppSpacing.sm),
            if (pets.isEmpty)
              const _EmptyExpenses(
                title: 'Add a pet first',
                message: 'Create a pet profile before recording its expenses.',
              )
            else if (filtered.isEmpty)
              const _EmptyExpenses(
                title: 'No expenses yet',
                message: 'Add food, veterinary, medicine and other pet-care costs here.',
              )
            else
              ...filtered.map((expense) => _expenseTile(expense, pets)),
            const SizedBox(height: AppSpacing.md),
            const Text('Expenses are kept locally during this app session. They are not backed up or synced.',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
      );
    },
  );

  Widget _summaryCard(String label, double amount, IconData icon, Color color) =>
    PaworaCard(padding: const EdgeInsets.all(AppSpacing.md), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 9),
        Text(_money(amount), maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.text)),
      ],
    ));

  Widget _categoryBreakdown(List<PetExpense> expenses) {
    final totals = <String, double>{};
    for (final expense in expenses) {
      totals.update(expense.category, (value) => value + expense.amount,
        ifAbsent: () => expense.amount);
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxValue = entries.first.value;
    return PaworaCard(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('This month by category',
          style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
        const SizedBox(height: AppSpacing.md),
        ...entries.take(5).map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(children: [
            Row(children: [
              Expanded(child: Text(entry.key,
                style: const TextStyle(fontSize: 12, color: AppColors.text, fontWeight: FontWeight.w700))),
              Text(_money(entry.value),
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 5),
            ClipRRect(borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: maxValue == 0 ? 0 : entry.value / maxValue,
                minHeight: 7,
                backgroundColor: AppColors.surfaceSoft,
                color: AppColors.primary,
              )),
          ]),
        )),
      ],
    ));
  }

  Widget _expenseTile(PetExpense expense, List<Pet> pets) {
    final pet = pets.where((item) => item.id == expense.petId).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PaworaCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 40, height: 40,
          decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
          child: const Icon(LucideIcons.receiptText, color: AppColors.primary, size: 19)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(expense.title, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
          const SizedBox(height: 3),
          Text('${pet?.name ?? 'General'} • ${expense.category}',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          const SizedBox(height: 3),
          Text('${_dateLabel(expense.date)} • ${expense.paymentMethod}',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          if (expense.recurrence != 'Does not repeat') Text('Repeats: ${expense.recurrence}', style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w700)),
          if (expense.vendor.isNotEmpty)
            Text(expense.vendor, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          if (expense.notes.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 4),
              child: Text(expense.notes, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted))),
          const SizedBox(height: 5),
          Text(_money(expense.amount),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.text)),
        ])),
        AppRecordActions(
          onEdit: () => _openForm(context, pets, existing: expense),
          onDelete: () => PetExpenseStore.instance.remove(expense.id),
        ),
      ])),
    );
  }

  Future<void> _openForm(BuildContext context, List<Pet> pets, {PetExpense? existing}) async {
    final value = await showModalBottomSheet<PetExpense>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => _PetExpenseForm(pets: pets, existing: existing),
    );
    if (value == null) return;
    if (existing == null) {
      PetExpenseStore.instance.add(value);
    } else {
      PetExpenseStore.instance.update(value);
    }
  }

  String _money(double value) => '${OwnerProfileStore.instance.currencySymbol}${value.toStringAsFixed(2)}';
  String _dateLabel(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
}

class _PetExpenseForm extends StatefulWidget {
  const _PetExpenseForm({required this.pets, this.existing});
  final List<Pet> pets;
  final PetExpense? existing;

  @override
  State<_PetExpenseForm> createState() => _PetExpenseFormState();
}

class _PetExpenseFormState extends State<_PetExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _vendor = TextEditingController();
  final _notes = TextEditingController();
  late String _petId;
  late String _category;
  late String _paymentMethod;
  late String _recurrence;
  late DateTime _date;

  static const _categories = [
    'Food & treats', 'Veterinary', 'Medicines', 'Vaccination',
    'Grooming', 'Accessories', 'Toys', 'Training', 'Boarding',
    'Insurance', 'Travel', 'Other',
  ];
  static const _paymentMethods = ['Cash', 'Card', 'UPI', 'Bank transfer', 'Other'];
  static const _recurrences = ['Does not repeat', 'Weekly', 'Monthly', 'Quarterly', 'Yearly'];

  @override
  void initState() {
    super.initState();
    final expense = widget.existing;
    _petId = expense?.petId ?? widget.pets.first.id;
    _category = expense?.category ?? _categories.first;
    _paymentMethod = expense?.paymentMethod ?? _paymentMethods.first;
    _recurrence = expense?.recurrence ?? _recurrences.first;
    _date = expense?.date ?? DateTime.now();
    _title.text = expense?.title ?? '';
    _amount.text = expense == null ? '' : expense.amount.toStringAsFixed(2);
    _vendor.text = expense?.vendor ?? '';
    _notes.text = expense?.notes ?? '';
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _vendor.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amount.text.trim());
    Navigator.of(context).pop(PetExpense(
      id: widget.existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      category: _category,
      amount: amount,
      date: _date,
      petId: _petId,
      paymentMethod: _paymentMethod,
      vendor: _vendor.text.trim(),
      notes: _notes.text.trim(),
      recurrence: _recurrence,
    ));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg,
      MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
    child: SingleChildScrollView(child: Form(
      key: _formKey,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.existing == null ? 'Add pet expense' : 'Edit pet expense',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: AppSpacing.md),
        _fieldLabel('Pet'),
        AppSelectField<String>(
          label: 'Pet',
          value: _petId,
          items: widget.pets.map((pet) => pet.id).toList(),
          itemLabel: (id) => widget.pets.firstWhere((pet) => pet.id == id).name,
          onChanged: (value) => setState(() => _petId = value),
        ),
        const SizedBox(height: AppSpacing.sm),
        _fieldLabel('Expense title'),
        TextFormField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) => value == null || value.trim().isEmpty ? 'Enter an expense title' : null,
          decoration: const InputDecoration(hintText: 'e.g. Monthly food purchase'),
        ),
        const SizedBox(height: AppSpacing.sm),
        _fieldLabel('Category'),
        AppSelectField<String>(
          label: 'Expense category',
          value: _category,
          items: _categories,
          itemLabel: (value) => value,
          onChanged: (value) => setState(() => _category = value),
        ),
        const SizedBox(height: AppSpacing.sm),
        _fieldLabel('Amount (${OwnerProfileStore.instance.currencySymbol})'),
        TextFormField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            final amount = double.tryParse(value?.trim() ?? '');
            if (amount == null || !amount.isFinite || amount <= 0) return 'Enter an amount greater than zero';
            return null;
          },
          decoration: InputDecoration(hintText: '0.00', prefixText: '${OwnerProfileStore.instance.currencySymbol} '),
        ),
        const SizedBox(height: AppSpacing.sm),
        _fieldLabel('Repeat expense'),
        AppSelectField<String>(label: 'Repeat expense', value: _recurrence, items: _recurrences, itemLabel: (value) => value, onChanged: (value) => setState(() => _recurrence = value)),
        const SizedBox(height: AppSpacing.sm),
        _fieldLabel('Expense date'),
        AppDateField(label: 'Expense date', value: _date, onChanged: (value) {
          if (value != null) setState(() => _date = DateTime(
            value.year, value.month, value.day, _date.hour, _date.minute));
        }),
        const SizedBox(height: AppSpacing.sm),
        _fieldLabel('Payment method'),
        AppSelectField<String>(
          label: 'Payment method',
          value: _paymentMethod,
          items: _paymentMethods,
          itemLabel: (value) => value,
          onChanged: (value) => setState(() => _paymentMethod = value),
        ),
        const SizedBox(height: AppSpacing.sm),
        _fieldLabel('Store / clinic (optional)'),
        TextFormField(controller: _vendor, textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Where did you spend it?')),
        const SizedBox(height: AppSpacing.sm),
        _fieldLabel('Notes (optional)'),
        TextFormField(controller: _notes, maxLines: 2,
          decoration: const InputDecoration(hintText: 'Add any details')),
        const SizedBox(height: AppSpacing.md),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: _save,
          child: Text(widget.existing == null ? 'Save expense' : 'Save changes'),
        )),
      ]),
    )),
  );

  Widget _fieldLabel(String value) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
  );
}

class _EmptyExpenses extends StatelessWidget {
  const _EmptyExpenses({required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => PaworaCard(child: Column(children: [
    const Icon(LucideIcons.wallet, size: 30, color: AppColors.primary),
    const SizedBox(height: AppSpacing.sm),
    Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
    const SizedBox(height: 4),
    Text(message, textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
  ]));
}
