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
  final _groupIdController = TextEditingController();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _currencyController = TextEditingController(text: 'USD');
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();
  final _participantIdController = TextEditingController();
  DateTime _expenseDate = DateTime.now();
  SplitType _splitType = SplitType.equal;
  bool _loaded = false;

  @override
  void dispose() {
    _groupIdController.dispose();
    _titleController.dispose();
    _amountController.dispose();
    _currencyController.dispose();
    _categoryController.dispose();
    _notesController.dispose();
    _participantIdController.dispose();
    super.dispose();
  }

  void _loadExisting() {
    if (!widget.isEditing || _loaded) return;
    final expenseAsync = ref.read(expenseDetailProvider(widget.expenseId!));
    expenseAsync.whenData((expense) {
      if (_loaded) return;
      _groupIdController.text = expense.groupId;
      _titleController.text = expense.title;
      _amountController.text = expense.amount.toString();
      _currencyController.text = expense.currency;
      _categoryController.text = expense.category ?? '';
      _notesController.text = expense.notes ?? '';
      _expenseDate = expense.expenseDate ?? DateTime.now();
      _splitType = expense.splitType;
      if (expense.participants.isNotEmpty) {
        _participantIdController.text = expense.participants.first.userId;
      }
      _loaded = true;
    });
  }

  Map<String, dynamic> _buildData(String paidByUserId) {
    final amount = double.parse(_amountController.text.trim());
    final participantId = _participantIdController.text.trim().isNotEmpty
        ? _participantIdController.text.trim()
        : paidByUserId;

    final base = {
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
      'participants': [
        {'userId': participantId},
        if (participantId != paidByUserId) {'userId': paidByUserId},
      ],
    };

    if (!widget.isEditing) {
      return {
        'groupId': _groupIdController.text.trim(),
        ...base,
      };
    }
    return base;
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

    if (widget.isEditing) {
      final expense = await controller.updateExpense(widget.expenseId!, data);
      if (!mounted) return;
      if (expense == null) {
        _showError();
        return;
      }
      ref.invalidate(expenseDetailProvider(widget.expenseId!));
      ref.invalidate(expensesListProvider);
      context.pop();
    } else {
      final expense = await controller.createExpense(data);
      if (!mounted) return;
      if (expense == null) {
        _showError();
        return;
      }
      ref.invalidate(expensesListProvider);
      context.go('/expenses/${expense.id}');
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ref.read(expenseControllerProvider).error.toString())),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEditing) {
      ref.listen(expenseDetailProvider(widget.expenseId!), (_, __) => _loadExisting());
      _loadExisting();
    }

    final isLoading = ref.watch(expenseControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Expense' : 'Add Expense'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.isEditing)
                TextFormField(
                  controller: _groupIdController,
                  decoration: const InputDecoration(labelText: 'Group ID'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Group ID is required'
                      : null,
                ),
              if (!widget.isEditing) const SizedBox(height: 16),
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
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.toApiValue()),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _splitType = v);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _participantIdController,
                decoration: const InputDecoration(
                  labelText: 'Participant User ID',
                  hintText: 'Leave empty to split with yourself',
                ),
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
                    : Text(widget.isEditing ? 'Save Changes' : 'Create Expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
