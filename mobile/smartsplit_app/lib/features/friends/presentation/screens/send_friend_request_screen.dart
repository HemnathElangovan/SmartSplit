import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/network/api_error_helper.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/friends/domain/entities/searchable_user.dart';
import 'package:smartsplit_app/features/friends/presentation/providers/friend_providers.dart';

class SendFriendRequestScreen extends ConsumerStatefulWidget {
  const SendFriendRequestScreen({super.key});

  @override
  ConsumerState<SendFriendRequestScreen> createState() =>
      _SendFriendRequestScreenState();
}

class _SendFriendRequestScreenState
    extends ConsumerState<SendFriendRequestScreen> {
  final _searchController = TextEditingController();
  final _messageController = TextEditingController();
  String _query = '';
  SearchableUser? _selectedUser;

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value.trim();
      if (_selectedUser != null &&
          !_matchesSelectedUser(_query, _selectedUser!)) {
        _selectedUser = null;
      }
    });
  }

  bool _matchesSelectedUser(String query, SearchableUser user) {
    if (query.isEmpty) return true;
    final lower = query.toLowerCase();
    return user.displayName.toLowerCase().contains(lower) ||
        user.email.toLowerCase().contains(lower) ||
        (user.username?.toLowerCase().contains(lower) ?? false);
  }

  void _selectUser(SearchableUser user) {
    setState(() {
      _selectedUser = user;
      _searchController.text = user.displayName;
      _query = user.displayName;
    });
    FocusScope.of(context).unfocus();
  }

  void _clearSelection() {
    setState(() {
      _selectedUser = null;
      _searchController.clear();
      _query = '';
    });
  }

  Future<void> _submit() async {
    final user = _selectedUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a user to send a friend request')),
      );
      return;
    }

    await ref.read(friendControllerProvider.notifier).sendRequest(
          friendUserId: user.id,
          friendDisplayName: user.displayName,
          friendEmail: user.email,
          friendAvatarUrl: user.avatarUrl,
          message: _messageController.text.trim().isEmpty
              ? null
              : _messageController.text.trim(),
        );

    if (!mounted) return;
    final state = ref.read(friendControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(extractApiErrorMessage(state.error!))),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Friend request sent')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(friendControllerProvider).isLoading;
    final resultsAsync = _selectedUser == null && _query.length >= 2
        ? ref.watch(userSearchProvider(_query))
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Send Friend Request')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search users',
                hintText: 'Email, username, or display name',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSelection,
                      )
                    : null,
              ),
              onChanged: _onSearchChanged,
            ),
            if (_selectedUser != null) ...[
              const SizedBox(height: 16),
              _SelectedUserCard(
                user: _selectedUser!,
                onClear: _clearSelection,
              ),
            ],
            if (_selectedUser == null && _query.length >= 2) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 280,
                child: resultsAsync == null
                    ? const SizedBox.shrink()
                    : AsyncValueWidget(
                        value: resultsAsync,
                        onRetry: () =>
                            ref.invalidate(userSearchProvider(_query)),
                        data: (page) {
                          if (page.content.isEmpty) {
                            return const EmptyView(
                              message: 'No users match your search.',
                              icon: Icons.person_search,
                            );
                          }
                          return ListView.separated(
                            itemCount: page.content.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final user = page.content[index];
                              return _UserSearchResultTile(
                                user: user,
                                onTap: () => _selectUser(user),
                              );
                            },
                          );
                        },
                      ),
              ),
            ] else if (_selectedUser == null && _query.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Type at least 2 characters to search.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 24),
            TextField(
              controller: _messageController,
              maxLines: 3,
              enabled: _selectedUser != null,
              decoration: const InputDecoration(
                labelText: 'Message (optional)',
                hintText: 'Add a note with your request',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: isLoading || _selectedUser == null ? null : _submit,
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Send Friend Request'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedUserCard extends StatelessWidget {
  const _SelectedUserCard({required this.user, required this.onClear});

  final SearchableUser user;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _UserAvatar(user: user),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (user.username != null && user.username!.isNotEmpty)
                    Text('@${user.username}'),
                  Text(user.email),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: onClear,
              tooltip: 'Clear selection',
            ),
          ],
        ),
      ),
    );
  }
}

class _UserSearchResultTile extends StatelessWidget {
  const _UserSearchResultTile({required this.user, required this.onTap});

  final SearchableUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: _UserAvatar(user: user),
        title: Text(user.displayName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (user.username != null && user.username!.isNotEmpty)
              Text('@${user.username}'),
            Text(user.email),
          ],
        ),
        isThreeLine: user.username != null && user.username!.isNotEmpty,
        onTap: onTap,
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.user});

  final SearchableUser user;

  @override
  Widget build(BuildContext context) {
    final initial = user.displayName.isNotEmpty
        ? user.displayName[0].toUpperCase()
        : '?';
    final avatarUrl = user.avatarUrl;
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      return CircleAvatar(backgroundImage: NetworkImage(avatarUrl));
    }
    return CircleAvatar(child: Text(initial));
  }
}
