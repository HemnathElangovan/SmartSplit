import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_builder_provider.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/bill_summary_card.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/participant_picker.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/split_preview_card.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/menu_cart_provider.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/shop_providers.dart';

class ExpenseBuilderScreen extends ConsumerStatefulWidget {
  const ExpenseBuilderScreen({super.key});

  @override
  ConsumerState<ExpenseBuilderScreen> createState() =>
      _ExpenseBuilderScreenState();
}

class _ExpenseBuilderScreenState extends ConsumerState<ExpenseBuilderScreen> {
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();
  final _taxController = TextEditingController(text: '0');
  final _discountController = TextEditingController(text: '0');
  final _tipController = TextEditingController(text: '0');
  final _serviceChargeController = TextEditingController(text: '0');

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _notesController.dispose();
    _taxController.dispose();
    _discountController.dispose();
    _tipController.dispose();
    _serviceChargeController.dispose();
    super.dispose();
  }

  void _syncBillFields(ExpenseBuilderState state) {
    if (_titleController.text.isEmpty && state.title.isNotEmpty) {
      _titleController.text = state.title;
    }
  }

  Future<void> _openMenuSelection(String shopId) async {
    ref.read(menuCartProvider.notifier).clear();
    final result = await context.push<List<ExpenseItem>>(
      '/shops/$shopId/menu?mode=select',
    );
    if (result != null && mounted) {
      ref.read(expenseBuilderProvider.notifier).setItems(result);
    }
  }

  Future<void> _handleNext(ExpenseBuilderState state, String? userId) async {
    final notifier = ref.read(expenseBuilderProvider.notifier);

    if (state.currentStep == ExpenseBuilderStep.generateBill && userId != null) {
      notifier.updateBillFields(
        title: _titleController.text,
        category: _categoryController.text.isEmpty
            ? null
            : _categoryController.text,
        notes:
            _notesController.text.isEmpty ? null : _notesController.text,
        tax: double.tryParse(_taxController.text) ?? 0,
        discount: double.tryParse(_discountController.text) ?? 0,
        tip: double.tryParse(_tipController.text) ?? 0,
        serviceCharge: double.tryParse(_serviceChargeController.text) ?? 0,
      );
      await notifier.calculateBill(userId);
      if (ref.read(expenseBuilderProvider).billCalculation != null) {
        notifier.nextStep();
      }
      return;
    }

    if (state.currentStep == ExpenseBuilderStep.chooseSplitType &&
        userId != null) {
      await notifier.calculateBill(userId);
    }

    if (state.currentStep == ExpenseBuilderStep.saveExpense && userId != null) {
      final expense = await notifier.saveExpense(userId);
      if (!mounted) return;
      if (expense != null) {
        ref.read(expenseBuilderProvider.notifier).reset();
        context.go('/expenses/${expense.id}');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(expenseBuilderProvider).error ?? 'Failed to save',
            ),
          ),
        );
      }
      return;
    }

    notifier.nextStep();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expenseBuilderProvider);
    final authAsync = ref.watch(authStateProvider);
    final userId = authAsync.valueOrNull?.id;
    _syncBillFields(state);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Expense'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            ref.read(expenseBuilderProvider.notifier).reset();
            context.pop();
          },
        ),
      ),
      body: Column(
        children: [
          _StepProgressBar(state: state),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: MaterialBanner(
                content: Text(state.error!),
                leading: const Icon(Icons.error_outline),
                actions: [
                  TextButton(
                    onPressed: () => ref
                        .read(expenseBuilderProvider.notifier)
                        .goToStep(state.currentStep),
                    child: const Text('Dismiss'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildStepContent(state, userId),
            ),
          ),
          _BottomNavBar(
            state: state,
            onBack: state.stepIndex > 0
                ? ref.read(expenseBuilderProvider.notifier).previousStep
                : null,
            onNext: state.canProceed && !state.isCalculating && !state.isSaving
                ? () => _handleNext(state, userId)
                : null,
            isLoading: state.isCalculating || state.isSaving,
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent(ExpenseBuilderState state, String? userId) {
    switch (state.currentStep) {
      case ExpenseBuilderStep.selectGroup:
        return _SelectGroupStep(
          key: const ValueKey('group'),
          selected: state.group,
          onSelect: ref.read(expenseBuilderProvider.notifier).selectGroup,
        );
      case ExpenseBuilderStep.selectShop:
        return _SelectShopStep(
          key: const ValueKey('shop'),
          selected: state.shop,
          onSelect: ref.read(expenseBuilderProvider.notifier).selectShop,
        );
      case ExpenseBuilderStep.selectItems:
        return _SelectItemsStep(
          key: const ValueKey('items'),
          shop: state.shop,
          items: state.items,
          currency: state.currency,
          onOpenMenu: state.shop != null
              ? () => _openMenuSelection(state.shop!.id)
              : null,
        );
      case ExpenseBuilderStep.selectParticipants:
        return _SelectParticipantsStep(
          key: const ValueKey('participants'),
          groupId: state.group?.id,
          selected: state.selectedParticipants,
          currentUserId: userId,
          onToggle: ref.read(expenseBuilderProvider.notifier).toggleParticipant,
          onSelectAll: (members) {
            final notifier = ref.read(expenseBuilderProvider.notifier);
            if (state.selectedParticipants.length == members.length) {
              notifier.setAllParticipants([]);
            } else {
              notifier.setAllParticipants(members);
            }
          },
        );
      case ExpenseBuilderStep.generateBill:
        return _GenerateBillStep(
          key: const ValueKey('bill'),
          state: state,
          titleController: _titleController,
          categoryController: _categoryController,
          notesController: _notesController,
          taxController: _taxController,
          discountController: _discountController,
          tipController: _tipController,
          serviceChargeController: _serviceChargeController,
          onRecalculate: userId != null
              ? () async {
                  ref.read(expenseBuilderProvider.notifier).updateBillFields(
                        title: _titleController.text,
                        category: _categoryController.text.isEmpty
                            ? null
                            : _categoryController.text,
                        notes: _notesController.text.isEmpty
                            ? null
                            : _notesController.text,
                        tax: double.tryParse(_taxController.text) ?? 0,
                        discount:
                            double.tryParse(_discountController.text) ?? 0,
                        tip: double.tryParse(_tipController.text) ?? 0,
                        serviceCharge:
                            double.tryParse(_serviceChargeController.text) ??
                                0,
                      );
                  await ref
                      .read(expenseBuilderProvider.notifier)
                      .calculateBill(userId);
                }
              : null,
        );
      case ExpenseBuilderStep.chooseSplitType:
        return _ChooseSplitStep(
          key: const ValueKey('split'),
          state: state,
          onSplitChanged: (type) {
            ref.read(expenseBuilderProvider.notifier).setSplitType(type);
            if (userId != null) {
              ref
                  .read(expenseBuilderProvider.notifier)
                  .calculateBill(userId);
            }
          },
        );
      case ExpenseBuilderStep.saveExpense:
        return _SaveExpenseStep(
          key: const ValueKey('save'),
          state: state,
        );
    }
  }
}

class _StepProgressBar extends StatelessWidget {
  const _StepProgressBar({required this.state});

  final ExpenseBuilderState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: state.progress,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Step ${state.stepIndex + 1} of ${state.totalSteps}: '
            '${ExpenseBuilderState.stepLabels[state.stepIndex]}',
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({
    required this.state,
    this.onBack,
    this.onNext,
    this.isLoading = false,
  });

  final ExpenseBuilderState state;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isLast = state.currentStep == ExpenseBuilderStep.saveExpense;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (onBack != null)
              OutlinedButton(
                onPressed: onBack,
                child: const Text('Back'),
              ),
            const Spacer(),
            FilledButton(
              onPressed: onNext,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isLast ? 'Save Expense' : 'Continue'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectGroupStep extends ConsumerWidget {
  const _SelectGroupStep({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final ExpenseGroup? selected;
  final ValueChanged<ExpenseGroup> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsListProvider);

    return AsyncValueWidget(
      value: groupsAsync,
      onRetry: () => ref.invalidate(groupsListProvider),
      data: (page) {
        if (page.content.isEmpty) {
          return const EmptyView(
            message: 'Create a group first to split expenses.',
            icon: Icons.groups_outlined,
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: page.content.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final group = page.content[index];
            final isSelected = selected?.id == group.id;
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: ListTile(
                leading: const Icon(Icons.groups_outlined),
                title: Text(group.name),
                subtitle: Text(
                  '${group.memberCount} members · ${group.defaultCurrency}',
                ),
                trailing: isSelected
                    ? Icon(Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary)
                    : null,
                onTap: () => onSelect(group),
              ),
            );
          },
        );
      },
    );
  }
}

class _SelectShopStep extends ConsumerWidget {
  const _SelectShopStep({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final Shop? selected;
  final ValueChanged<Shop> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopsAsync = ref.watch(shopsListProvider);

    return AsyncValueWidget(
      value: shopsAsync,
      onRetry: () => ref.invalidate(shopsListProvider),
      data: (page) {
        if (page.content.isEmpty) {
          return const EmptyView(
            message: 'Add a shop to select from its menu.',
            icon: Icons.store_outlined,
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: page.content.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final shop = page.content[index];
            final isSelected = selected?.id == shop.id;
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: ListTile(
                leading: const Icon(Icons.store_outlined),
                title: Text(shop.name),
                subtitle: shop.address != null ? Text(shop.address!) : null,
                trailing: isSelected
                    ? Icon(Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary)
                    : null,
                onTap: () => onSelect(shop),
              ),
            );
          },
        );
      },
    );
  }
}

class _SelectItemsStep extends StatelessWidget {
  const _SelectItemsStep({
    super.key,
    required this.shop,
    required this.items,
    required this.currency,
    this.onOpenMenu,
  });

  final Shop? shop;
  final List<ExpenseItem> items;
  final String currency;
  final VoidCallback? onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final formatter = currencyFormat(currency);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (shop != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.store),
              title: Text(shop!.name),
              subtitle: const Text('Tap to browse menu'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onOpenMenu,
            ),
          ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          EmptyView(
            message: 'No items selected yet.',
            icon: Icons.restaurant_menu,
            action: onOpenMenu,
            actionLabel: 'Browse Menu',
          )
        else ...[
          Text(
            'Selected Items (${items.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Card(
              child: ListTile(
                title: Text(item.name),
                subtitle: Text('Qty: ${item.quantity}'),
                trailing: Text(formatter.format(item.amount * item.quantity)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onOpenMenu,
            icon: const Icon(Icons.edit),
            label: const Text('Edit Selection'),
          ),
        ],
      ],
    );
  }
}

class _SelectParticipantsStep extends ConsumerWidget {
  const _SelectParticipantsStep({
    super.key,
    required this.groupId,
    required this.selected,
    required this.onToggle,
    required this.onSelectAll,
    this.currentUserId,
  });

  final String? groupId;
  final List<GroupMember> selected;
  final ValueChanged<GroupMember> onToggle;
  final ValueChanged<List<GroupMember>> onSelectAll;
  final String? currentUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (groupId == null) {
      return const EmptyView(message: 'Select a group first.');
    }

    final membersAsync = ref.watch(groupMembersProvider(groupId!));

    return AsyncValueWidget(
      value: membersAsync,
      onRetry: () => ref.invalidate(groupMembersProvider(groupId!)),
      data: (members) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ParticipantPicker(
            members: members,
            selected: selected,
            onToggle: onToggle,
            currentUserId: currentUserId,
            onSelectAll: () => onSelectAll(members),
          ),
        ],
      ),
    );
  }
}

class _GenerateBillStep extends StatelessWidget {
  const _GenerateBillStep({
    super.key,
    required this.state,
    required this.titleController,
    required this.categoryController,
    required this.notesController,
    required this.taxController,
    required this.discountController,
    required this.tipController,
    required this.serviceChargeController,
    this.onRecalculate,
  });

  final ExpenseBuilderState state;
  final TextEditingController titleController;
  final TextEditingController categoryController;
  final TextEditingController notesController;
  final TextEditingController taxController;
  final TextEditingController discountController;
  final TextEditingController tipController;
  final TextEditingController serviceChargeController;
  final VoidCallback? onRecalculate;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextFormField(
          controller: titleController,
          decoration: const InputDecoration(labelText: 'Expense Title'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: categoryController,
          decoration: const InputDecoration(labelText: 'Category'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: taxController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Tax'),
                onChanged: (_) => onRecalculate?.call(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: discountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Discount'),
                onChanged: (_) => onRecalculate?.call(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: tipController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Tip'),
                onChanged: (_) => onRecalculate?.call(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: serviceChargeController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Service Charge'),
                onChanged: (_) => onRecalculate?.call(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: notesController,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Notes'),
        ),
        const SizedBox(height: 16),
        if (state.isCalculating)
          const Center(child: CircularProgressIndicator())
        else if (state.billCalculation != null)
          BillSummaryCard(
            calculation: state.billCalculation!,
            showShares: true,
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Items subtotal: '
                    '${currencyFormat(state.currency).format(state.itemsSubtotal)}',
                  ),
                  const SizedBox(height: 12),
                  const Text('Tap Continue to calculate the bill'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ChooseSplitStep extends StatelessWidget {
  const _ChooseSplitStep({
    super.key,
    required this.state,
    required this.onSplitChanged,
  });

  final ExpenseBuilderState state;
  final ValueChanged<SplitType> onSplitChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'How should we split?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...SplitType.values.map(
          (type) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: state.splitType == type
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  width: state.splitType == type ? 2 : 1,
                ),
              ),
              child: RadioListTile<SplitType>(
                value: type,
                groupValue: state.splitType,
                onChanged: (v) {
                  if (v != null) onSplitChanged(v);
                },
                title: Text(type.toApiValue()),
                subtitle: Text(_splitDescription(type)),
              ),
            ),
          ),
        ),
        if (state.billCalculation != null) ...[
          const SizedBox(height: 16),
          SplitPreviewCard(
            calculation: state.billCalculation!,
            members: state.selectedParticipants,
            splitType: state.splitType,
          ),
        ],
      ],
    );
  }

  String _splitDescription(SplitType type) {
    switch (type) {
      case SplitType.equal:
        return 'Split equally among all participants';
      case SplitType.custom:
        return 'Set custom amounts per person';
      case SplitType.percentage:
        return 'Split by percentage shares';
      case SplitType.weighted:
        return 'Split by weight factors';
      case SplitType.itemWise:
        return 'Assign items to specific people';
    }
  }
}

class _SaveExpenseStep extends StatelessWidget {
  const _SaveExpenseStep({super.key, required this.state});

  final ExpenseBuilderState state;

  @override
  Widget build(BuildContext context) {
    final calc = state.billCalculation;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Review & Save',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        _ReviewRow(label: 'Group', value: state.group?.name ?? '—'),
        _ReviewRow(label: 'Shop', value: state.shop?.name ?? '—'),
        _ReviewRow(label: 'Title', value: state.title),
        _ReviewRow(label: 'Items', value: '${state.items.length}'),
        _ReviewRow(
          label: 'Participants',
          value: '${state.selectedParticipants.length}',
        ),
        _ReviewRow(label: 'Split', value: state.splitType.toApiValue()),
        const SizedBox(height: 16),
        if (calc != null) ...[
          BillSummaryCard(calculation: calc, showShares: true),
          const SizedBox(height: 16),
          SplitPreviewCard(
            calculation: calc,
            members: state.selectedParticipants,
          ),
        ],
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
