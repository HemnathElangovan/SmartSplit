import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/users/user_profile.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_builder_provider.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/bill_summary_card.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/participant_picker.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/split_preview_card.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/split_type_config_section.dart';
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

  void _syncTitleFromState(ExpenseBuilderState state) {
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
      _scheduleBillPreview();
    }
  }

  void _scheduleBillPreview() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _syncBillFieldsToProvider();
      final state = ref.read(expenseBuilderProvider);
      if (!state.canCalculate) return;
      await ref.read(expenseBuilderProvider.notifier).calculateBill();
    });
  }

  void _syncGroupMembers(List<GroupMember> members, String? currentUserId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(expenseBuilderProvider.notifier).setGroupMembers(members);
      ref
          .read(expenseBuilderProvider.notifier)
          .initializePaidBy(currentUserId, members);
    });
  }

  void _syncBillFieldsToProvider() {
    ref.read(expenseBuilderProvider.notifier).updateBillFields(
          title: _titleController.text,
          category: _categoryController.text.trim().isEmpty
              ? null
              : _categoryController.text.trim(),
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
          tax: double.tryParse(_taxController.text) ?? 0,
          discount: double.tryParse(_discountController.text) ?? 0,
          tip: double.tryParse(_tipController.text) ?? 0,
          serviceCharge: double.tryParse(_serviceChargeController.text) ?? 0,
        );
  }

  Future<void> _saveExpense() async {
    _syncBillFieldsToProvider();
    final expense = await ref.read(expenseBuilderProvider.notifier).saveExpense();
    if (!mounted) return;

    if (expense != null) {
      ref.read(expenseBuilderProvider.notifier).reset();
      context.push('/expenses/${expense.id}');
      return;
    }

    final error = ref.read(expenseBuilderProvider).error;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expenseBuilderProvider);
    final authAsync = ref.watch(authStateProvider);
    final currentUserId = authAsync.valueOrNull?.id;
    final groupsAsync = ref.watch(groupsListProvider);
    final shopsAsync = ref.watch(shopsListProvider);
    final membersAsync = state.group == null
        ? const AsyncValue<List<GroupMember>>.data([])
        : ref.watch(groupMembersProvider(state.group!.id));

    _syncTitleFromState(state);

    membersAsync.whenData((members) => _syncGroupMembers(members, currentUserId));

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
          if (state.error != null)
            MaterialBanner(
              content: Text(state.error!),
              leading: const Icon(Icons.error_outline),
              actions: [
                TextButton(
                  onPressed: () =>
                      ref.read(expenseBuilderProvider.notifier).clearError(),
                  child: const Text('Dismiss'),
                ),
              ],
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Group'),
                  groupsAsync.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (error, _) => ErrorView(
                      error: error,
                      onRetry: () => ref.invalidate(groupsListProvider),
                    ),
                    data: (page) {
                      if (page.content.isEmpty) {
                        return const EmptyView(
                          message: 'Create a group first to split expenses.',
                          icon: Icons.groups_outlined,
                        );
                      }
                      ExpenseGroup? selectedGroup;
                      if (state.group != null) {
                        for (final group in page.content) {
                          if (group.id == state.group!.id) {
                            selectedGroup = group;
                            break;
                          }
                        }
                      }
                      return DropdownButtonFormField<ExpenseGroup>(
                        value: selectedGroup,
                        decoration: const InputDecoration(
                          labelText: 'Select a group',
                          border: OutlineInputBorder(),
                        ),
                        items: page.content
                            .map(
                              (group) => DropdownMenuItem(
                                value: group,
                                child: Text(
                                  '${group.name} (${group.memberCount} members)',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (group) {
                          if (group == null) return;
                          ref
                              .read(expenseBuilderProvider.notifier)
                              .selectGroup(group);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'Shop'),
                  shopsAsync.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (error, _) => ErrorView(
                      error: error,
                      onRetry: () => ref.invalidate(shopsListProvider),
                    ),
                    data: (page) {
                      if (page.content.isEmpty) {
                        return const EmptyView(
                          message: 'Add a shop to pick items from its menu.',
                          icon: Icons.store_outlined,
                        );
                      }
                      Shop? selectedShop;
                      if (state.shop != null) {
                        for (final shop in page.content) {
                          if (shop.id == state.shop!.id) {
                            selectedShop = shop;
                            break;
                          }
                        }
                      }
                      return DropdownButtonFormField<Shop>(
                        value: selectedShop,
                        decoration: const InputDecoration(
                          labelText: 'Select a shop',
                          border: OutlineInputBorder(),
                        ),
                        items: page.content
                            .map(
                              (shop) => DropdownMenuItem(
                                value: shop,
                                child: Text(shop.name),
                              ),
                            )
                            .toList(),
                        onChanged: (shop) {
                          if (shop == null) return;
                          ref.read(expenseBuilderProvider.notifier).selectShop(shop);
                          if (_titleController.text.trim().isEmpty) {
                            _titleController.text = shop.name;
                          }
                          _openMenuSelection(shop.id);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'Menu Items'),
                  if (state.shop == null)
                    const EmptyView(
                      message: 'Select a shop to choose menu items.',
                      icon: Icons.restaurant_menu,
                    )
                  else ...[
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.store),
                        title: Text(state.shop!.name),
                        subtitle: Text(
                          state.items.isEmpty
                              ? 'Tap to browse the menu'
                              : '${state.items.length} items selected',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _openMenuSelection(state.shop!.id),
                      ),
                    ),
                    if (state.items.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      ...state.items.map(
                        (item) => Card(
                          child: ListTile(
                            title: Text(item.name),
                            subtitle: Text('Qty: ${item.quantity}'),
                            trailing: Text(
                              currencyFormat(state.currency)
                                  .format(item.amount * item.quantity),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Subtotal: ${currencyFormat(state.currency).format(state.itemsSubtotal)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'Split With'),
                  if (state.group == null)
                    const EmptyView(message: 'Select a group to choose members.')
                  else
                    membersAsync.when(
                      loading: () => const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      error: (error, _) => ErrorView(
                        error: error,
                        onRetry: () =>
                            ref.invalidate(groupMembersProvider(state.group!.id)),
                      ),
                      data: (members) => ParticipantPicker(
                        members: members,
                        selected: state.selectedParticipants,
                        onToggle: (member) {
                          ref
                              .read(expenseBuilderProvider.notifier)
                              .toggleParticipant(member);
                          _scheduleBillPreview();
                        },
                        currentUserId: currentUserId,
                        onSelectAll: () {
                          final notifier =
                              ref.read(expenseBuilderProvider.notifier);
                          if (state.selectedParticipants.length ==
                              members.length) {
                            notifier.setAllParticipants([]);
                          } else {
                            notifier.setAllParticipants(members);
                          }
                          _scheduleBillPreview();
                        },
                        emptyMeansAll: true,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'Paid By'),
                  if (state.group == null)
                    const EmptyView(message: 'Select a group first.')
                  else
                    membersAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (members) {
                        if (members.isEmpty) {
                          return const EmptyView(
                            message: 'No members available in this group.',
                          );
                        }
                        return DropdownButtonFormField<String>(
                          value: state.paidByUserId,
                          decoration: const InputDecoration(
                            labelText: 'Who paid?',
                            border: OutlineInputBorder(),
                          ),
                          items: members
                              .map(
                                (member) => DropdownMenuItem(
                                  value: member.userId,
                                  child: Text(
                                    member.userId == currentUserId
                                        ? '${member.displayName} (You)'
                                        : member.displayName,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (userId) {
                            ref
                                .read(expenseBuilderProvider.notifier)
                                .setPaidByUserId(userId);
                            _scheduleBillPreview();
                          },
                        );
                      },
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'Split Type'),
                  ...SplitType.values.map(
                    (type) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: state.splitType == type
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context)
                                    .colorScheme
                                    .outlineVariant,
                            width: state.splitType == type ? 2 : 1,
                          ),
                        ),
                        child: RadioListTile<SplitType>(
                          value: type,
                          groupValue: state.splitType,
                          onChanged: (value) {
                            if (value == null) return;
                            ref
                                .read(expenseBuilderProvider.notifier)
                                .setSplitType(value);
                            _scheduleBillPreview();
                          },
                          title: Text(type.displayLabel),
                          subtitle: Text(type.description),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'Split Configuration'),
                  if (state.group == null)
                    const EmptyView(message: 'Select a group to configure the split.')
                  else
                    membersAsync.maybeWhen(
                      data: (members) => SplitTypeConfigSection(
                        participants: effectiveParticipants(state, members),
                        onChanged: _scheduleBillPreview,
                      ),
                      orElse: () => const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'Bill Details'),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Expense title',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _scheduleBillPreview(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Category (optional)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _scheduleBillPreview(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _taxController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Tax',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => _scheduleBillPreview(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: TextFormField(
                          controller: _discountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Discount',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => _scheduleBillPreview(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _tipController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Tip',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => _scheduleBillPreview(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: TextFormField(
                          controller: _serviceChargeController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Service charge',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => _scheduleBillPreview(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Bill Preview',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: state.canCalculate
                            ? () async {
                                _syncBillFieldsToProvider();
                                await ref
                                    .read(expenseBuilderProvider.notifier)
                                    .calculateBill();
                              }
                            : null,
                        child: state.isCalculating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Calculate'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (state.isCalculating)
                    const Center(child: CircularProgressIndicator())
                  else if (state.billCalculation != null) ...[
                    membersAsync.maybeWhen(
                      data: (members) {
                        final profileMap = {
                          for (final member in members)
                            member.userId:
                                ResolvedUserProfile.fromGroupMember(member),
                        };
                        return BillSummaryCard(
                          calculation: state.billCalculation!,
                          showShares: true,
                          userProfiles: profileMap,
                        );
                      },
                      orElse: () => BillSummaryCard(
                        calculation: state.billCalculation!,
                        showShares: true,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    membersAsync.maybeWhen(
                      data: (members) => SplitPreviewCard(
                        calculation: state.billCalculation!,
                        members: effectiveParticipants(state, members),
                        splitType: state.splitType,
                      ),
                      orElse: () => const SizedBox.shrink(),
                    ),
                  ] else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          state.items.isEmpty
                              ? 'Select menu items to preview the bill.'
                              : !state.isSplitConfigValid
                                  ? 'Complete the split configuration above to calculate.'
                                  : 'Tap Calculate to preview the bill.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  const SizedBox(height: 88),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: FilledButton(
            onPressed: state.canSave && !state.isSaving && !state.isCalculating
                ? _saveExpense
                : null,
            child: state.isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Create Expense'),
          ),
        ),
      ),
    );
  }
}
