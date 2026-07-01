import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/friends/presentation/providers/friend_providers.dart';

class FriendsSearchScreen extends ConsumerStatefulWidget {
  const FriendsSearchScreen({super.key});

  @override
  ConsumerState<FriendsSearchScreen> createState() => _FriendsSearchScreenState();
}

class _FriendsSearchScreenState extends ConsumerState<FriendsSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String value) {
    setState(() => _query = value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = _query.isEmpty
        ? null
        : ref.watch(friendsSearchProvider(_query));

    return Scaffold(
      appBar: AppBar(title: const Text('Search Friends')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search by name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          _search('');
                        },
                      )
                    : null,
              ),
              onChanged: _search,
              onSubmitted: _search,
            ),
          ),
          Expanded(
            child: _query.isEmpty
                ? const Center(child: Text('Type a name to search your friends'))
                : resultsAsync == null
                    ? const SizedBox.shrink()
                    : AsyncValueWidget(
                        value: resultsAsync,
                        onRetry: () =>
                            ref.invalidate(friendsSearchProvider(_query)),
                        data: (page) {
                          if (page.content.isEmpty) {
                            return const EmptyView(
                              message: 'No friends match your search.',
                              icon: Icons.search_off,
                            );
                          }
                          return ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: page.content.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final friend = page.content[index];
                              return Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    child: Text(
                                      friend.displayName[0].toUpperCase(),
                                    ),
                                  ),
                                  title: Text(friend.displayName),
                                  subtitle: Text(friend.email ?? ''),
                                  onTap: () => context.push(
                                    '/friends/${friend.friendUserId}',
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
