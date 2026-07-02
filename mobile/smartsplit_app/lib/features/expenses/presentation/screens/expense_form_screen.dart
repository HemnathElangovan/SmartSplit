import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, this.expenseId});

  final String? expenseId;

  bool get isEditing => expenseId != null;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _currencyController = TextEditingController(text: 'USD');
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _expenseDate = DateTime.now();
  SplitType _splitType = SplitType.equal;
  bool _loaded = false;
  List<Map<String, String>> _participants = const [];

  @override
  void initState() {
    super.initState();
    if (!widget.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.go('/expenses/builder');
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _currencyController.dispose();
    _categoryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadExisting() {
    if (!widget.isEditing || _loaded) return;
    final expenseAsync = ref.read(expenseDetailProvider(widget.expenseId!));
    expenseAsync.whenData((expense) {
      if (_loaded) return;
      _titleController.text = expense.title;
      _amountController.text = expense.amount.toString();
      _currencyController.text = expense.currency;
      _categoryController.text = expense.category ?? '';
      _notesController.text = expense.notes ?? '';
      _expenseDate = expense.expenseDate ?? DateTime.now();
      _splitType = expense.splitType;
      _participants = expense.participants
          .map((participant) => {'userId': participant.userId})
          .toList();
      _loaded = true;
    });
  }

  Map<String, dynamic> _buildData(String paidByUserId) {
    final amount = double.parse(_amountController.text.trim());
    return {
      'paidByUserId': paidByUserId,
      'title': _titleController.text.trim(),
      'amount': amount,
      'currency': _currencyController.text.trim().toUpperCase(),
      'category': _categoryController.text.trim().isEmpty
          ? null
          : _categoryController.text.trim(),
      'notes': _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      'splitType': _splitType.toApiValue(),
      'expenseDate': DateFormat('yyyy-MM-dd').format(_expenseDate),
      'participants': _participants,
    };
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expenseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _expenseDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = await ref.read(authStateProvider.future);
    if (user == null || !mounted) return;

    final data = _buildData(user.id);
    final controller = ref.read(expenseControllerProvider.notifier);
    final expense = await controller.updateExpense(widget.expenseId!, data);
    if (!mounted) return;
    if (expense == null) {
      _showError();
      return;
    }
    ref.invalidate(expenseDetailProvider(widget.expenseId!));
    ref.invalidate(expensesListProvider);
    context.pop();
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ref.read(expenseControllerProvider).error.toString()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isEditing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    ref.listen(expenseDetailProvider(widget.expenseId!), (_, __) => _loadExisting());
    _loadExisting();

    final isLoading = ref.watch(expenseControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Expense')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Amount is required';
                  final parsed = double.tryParse(v);
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _currencyController,
                decoration: const InputDecoration(labelText: 'Currency'),
                validator: (v) {
                  if (v == null || v.trim().length != 3) {
                    return 'Enter a 3-letter currency code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Expense Date'),
                subtitle: Text(DateFormat.yMMMd().format(_expenseDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<SplitType>(
                value: _splitType,
                decoration: const InputDecoration(labelText: 'Split Type'),
                items: SplitType.values
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(type.displayLabel),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _splitType = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
