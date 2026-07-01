import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/shop_providers.dart';

class ShopsListScreen extends ConsumerStatefulWidget {
  const ShopsListScreen({super.key});

  @override
  ConsumerState<ShopsListScreen> createState() => _ShopsListScreenState();
}

class _ShopsListScreenState extends ConsumerState<ShopsListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shopsAsync = _query.isEmpty
        ? ref.watch(shopsListProvider)
        : ref.watch(shopsSearchProvider(_query));

    return Scaffold(
      appBar: AppBar(title: const Text('Shops')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/shops/create'),
        icon: const Icon(Icons.store),
        label: const Text('Add Shop'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search shops...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: AsyncValueWidget(
              value: shopsAsync,
              onRetry: () => _query.isEmpty
                  ? ref.invalidate(shopsListProvider)
                  : ref.invalidate(shopsSearchProvider(_query)),
              data: (page) {
                if (page.content.isEmpty) {
                  return EmptyView(
                    message: _query.isEmpty
                        ? 'No shops yet. Add your first shop.'
                        : 'No shops match your search.',
                    icon: Icons.store_outlined,
                    action: _query.isEmpty
                        ? () => context.push('/shops/create')
                        : null,
                    actionLabel: _query.isEmpty ? 'Add Shop' : null,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    if (_query.isEmpty) {
                      ref.invalidate(shopsListProvider);
                    } else {
                      ref.invalidate(shopsSearchProvider(_query));
                    }
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: page.content.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        _ShopTile(shop: page.content[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopTile extends StatelessWidget {
  const _ShopTile({required this.shop});

  final Shop shop;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.store)),
        title: Text(shop.name),
        subtitle: Text(shop.address ?? shop.description ?? 'No address'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/shops/${shop.id}'),
      ),
    );
  }
}
