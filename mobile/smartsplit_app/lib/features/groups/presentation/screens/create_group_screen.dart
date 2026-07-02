import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend.dart';
import 'package:smartsplit_app/features/friends/presentation/providers/friend_providers.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  int _step = 0;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _currencyController = TextEditingController(text: 'INR');
  final Set<String> _selectedFriendIds = {};
  bool _simplifyDebts = true;
  final bool _allowMemberInvites = true;

  static const _stepLabels = ['Details', 'Members', 'Review'];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = await ref.read(authStateProvider.future);
    if (user == null || !mounted) return;

    final group = await ref.read(groupControllerProvider.notifier).createGroup(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          defaultCurrency: _currencyController.text.trim().toUpperCase(),
          simplifyDebts: _simplifyDebts,
          allowMemberInvites: _allowMemberInvites,
          myDisplayName: user.displayName,
          myEmail: user.email,
        );

    if (!mounted) return;
    final state = ref.read(groupControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    if (group != null && _selectedFriendIds.isNotEmpty) {
      final friendsPage = await ref.read(friendsListProvider.future);
      final friends = friendsPage.content
          .where((f) => _selectedFriendIds.contains(f.friendUserId));
      for (final friend in friends) {
        await ref.read(groupControllerProvider.notifier).inviteMember(
              group.id,
              userId: friend.friendUserId,
              displayName: friend.displayName,
              email: friend.email,
            );
      }
    }

    ref.invalidate(groupsListProvider);
    if (!mounted) return;
    if (group != null) {
      context.go('/groups/${group.id}');
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(groupControllerProvider).isLoading;
    final friendsAsync = ref.watch(friendsListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Group')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: StepProgressIndicator(
              currentStep: _step,
              totalSteps: 3,
              labels: _stepLabels,
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildStep(friendsAsync),
            ),
          ),
          _BottomBar(
            step: _step,
            isLoading: isLoading,
            onBack: _step > 0 ? () => setState(() => _step--) : null,
            onNext: _step < 2 ? _nextStep : _submit,
            nextLabel: _step < 2 ? 'Continue' : 'Create Group',
          ),
        ],
      ),
    );
  }

  void _nextStep() {
    if (_step == 0 && !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _step++);
  }

  Widget _buildStep(AsyncValue friendsAsync) {
    switch (_step) {
      case 0:
        return SingleChildScrollView(
          key: const ValueKey('details'),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Group Name',
                    hintText: 'Weekend Trip, Roommates...',
                    prefixIcon: Icon(Icons.groups_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _currencyController,
                  decoration: const InputDecoration(
                    labelText: 'Currency',
                    prefixIcon: Icon(Icons.currency_exchange),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  title: const Text('Simplify debts'),
                  subtitle: const Text('Optimize who pays whom'),
                  value: _simplifyDebts,
                  onChanged: (v) => setState(() => _simplifyDebts = v),
                ),
              ],
            ),
          ),
        );
      case 1:
        return AsyncValueWidget(
          key: const ValueKey('members'),
          value: friendsAsync,
          onRetry: () => ref.invalidate(friendsListProvider),
          data: (page) {
            if (page.content.isEmpty) {
              return EmptyState(
                headline: 'No Friends Yet',
                description: 'Add friends first, or skip and invite later.',
                icon: Icons.people_outline,
                actionLabel: 'Skip',
                onAction: () => setState(() => _step++),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: page.content.length,
              itemBuilder: (context, index) {
                final friend = page.content[index] as Friend;
                final selected =
                    _selectedFriendIds.contains(friend.friendUserId);
                return Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: CheckboxListTile(
                    value: selected,
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _selectedFriendIds.add(friend.friendUserId);
                        } else {
                          _selectedFriendIds.remove(friend.friendUserId);
                        }
                      });
                    },
                    secondary: UserAvatar(name: friend.displayName, radius: 22),
                    title: Text(friend.displayName),
                    subtitle: Text(friend.email ?? ''),
                  ),
                );
              },
            );
          },
        );
      default:
        return SingleChildScrollView(
          key: const ValueKey('review'),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _nameController.text,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (_descriptionController.text.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(_descriptionController.text),
                  ],
                  const Divider(height: AppSpacing.lg),
                  _ReviewRow(
                    label: 'Currency',
                    value: _currencyController.text.toUpperCase(),
                  ),
                  _ReviewRow(
                    label: 'Members to invite',
                    value: '${_selectedFriendIds.length}',
                  ),
                  _ReviewRow(
                    label: 'Simplify debts',
                    value: _simplifyDebts ? 'Yes' : 'No',
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.step,
    required this.isLoading,
    this.onBack,
    required this.onNext,
    required this.nextLabel,
  });

  final int step;
  final bool isLoading;
  final VoidCallback? onBack;
  final VoidCallback onNext;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            if (onBack != null)
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading ? null : onBack,
                  child: const Text('Back'),
                ),
              ),
            if (onBack != null) const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: isLoading ? null : onNext,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(nextLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
