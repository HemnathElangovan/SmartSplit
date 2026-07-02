import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_colors.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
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
  int _filterIndex = 0;

  static const _filters = ['All', 'Favourite', 'Nearby', 'Recent'];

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
        icon: const Icon(Icons.add_business),
        label: const Text('Add Shop'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: AppSearchBar(
              controller: _searchController,
              hint: 'Search restaurants & shops...',
              onChanged: (v) => setState(() => _query = v.trim()),
              onClear: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
          ),
          FilterChipsRow(
            labels: _filters,
            selectedIndex: _filterIndex,
            onSelected: (i) => setState(() => _filterIndex = i),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: AsyncValueWidget(
              value: shopsAsync,
              onRetry: () => _query.isEmpty
                  ? ref.invalidate(shopsListProvider)
                  : ref.invalidate(shopsSearchProvider(_query)),
              data: (page) {
                if (page.content.isEmpty) {
                  return EmptyState(
                    headline: 'No Shops',
                    description: _query.isEmpty
                        ? 'Create your first restaurant or shop.'
                        : 'No shops match your search.',
                    icon: Icons.store_outlined,
                    actionLabel: _query.isEmpty ? 'Add Shop' : null,
                    onAction:
                        _query.isEmpty ? () => context.push('/shops/create') : null,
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
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: page.content.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) =>
                        _ShopCard(shop: page.content[index]),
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

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.shop});

  final Shop shop;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/shops/${shop.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 100,
              color: AppColors.success.withValues(alpha: 0.1),
              child: shop.imageUrl != null
                  ? Image.network(shop.imageUrl!, fit: BoxFit.cover)
                  : const Center(
                      child: Icon(Icons.store, size: 48, color: AppColors.success),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          shop.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.favorite_border, size: 20),
                        onPressed: () {},
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  if (shop.address != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            shop.address!,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (shop.merchantUpi != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(Icons.qr_code, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          shop.merchantUpi!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
