import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/core/widgets/shimmer_skeleton.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/menu_providers.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/shop_providers.dart';
import 'package:smartsplit_app/features/shops/presentation/widgets/menu_manage_item_tile.dart';

class ShopDetailsScreen extends ConsumerWidget {
  const ShopDetailsScreen({super.key, required this.shopId});

  final String shopId;

  void _openAddMenuItem(BuildContext context) {
    context.push('/shops/$shopId/menu/items/create');
  }

  void _openEditMenuItem(
    BuildContext context,
    MenuItemWithCategory entry,
  ) {
    context.push(
      '/shops/$shopId/menu/items/${entry.item.id}/edit',
      extra: entry,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    MenuItemWithCategory entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Menu Item'),
        content: Text('Delete "${entry.item.name}" from the menu?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final deleted = await ref
        .read(menuControllerProvider.notifier)
        .deleteMenuItem(entry.item.id);

    if (!context.mounted) return;

    if (deleted) {
      ref.invalidate(shopMenuProvider(shopId));
      ref.invalidate(shopDetailProvider(shopId));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Menu item deleted')),
      );
    } else {
      final state = ref.read(menuControllerProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopAsync = ref.watch(shopDetailProvider(shopId));
    final menuAsync = ref.watch(shopMenuProvider(shopId));
    final actionState = ref.watch(shopControllerProvider);
    final menuActionState = ref.watch(menuControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restaurant_menu),
            tooltip: 'View Menu',
            onPressed: () => context.push('/shops/$shopId/menu'),
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Shop',
            onPressed: () => context.push('/shops/$shopId/edit'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: menuActionState.isLoading ? null : () => _openAddMenuItem(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Menu Item'),
      ),
      body: AsyncValueWidget(
        value: shopAsync,
        onRetry: () => ref.invalidate(shopDetailProvider(shopId)),
        data: (shop) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(shopDetailProvider(shopId));
            ref.invalidate(shopMenuProvider(shopId));
            await ref.read(shopMenuProvider(shopId).future);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        shop.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (shop.description != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(shop.description!),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Card(
                        child: Column(
                          children: [
                            if (shop.address != null)
                              ListTile(
                                leading: const Icon(Icons.location_on_outlined),
                                title: const Text('Address'),
                                subtitle: Text(shop.address!),
                              ),
                            if (shop.phone != null)
                              ListTile(
                                leading: const Icon(Icons.phone_outlined),
                                title: const Text('Phone'),
                                subtitle: Text(shop.phone!),
                              ),
                            if (shop.merchantUpi != null)
                              ListTile(
                                leading: const Icon(Icons.payment_outlined),
                                title: const Text('UPI'),
                                subtitle: Text(shop.merchantUpi!),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/shops/$shopId/menu'),
                        icon: const Icon(Icons.restaurant_menu),
                        label: const Text('View Customer Menu'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton.icon(
                        onPressed: actionState.isLoading
                            ? null
                            : () => _confirmDeleteShop(context, ref),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete Shop'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: SectionHeader(
                    title: 'Manage Menu',
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: Text(
                    'Add, edit, or remove items for this shop',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ),
              ..._buildMenuSlivers(
                context,
                ref,
                menuAsync,
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 88),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMenuSlivers(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<MenuCategory>> menuAsync,
  ) {
    return menuAsync.when(
      loading: () => const [
        SliverToBoxAdapter(child: ShimmerList(itemCount: 4)),
      ],
      error: (error, _) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ErrorView(
              error: error,
              onRetry: () => ref.invalidate(shopMenuProvider(shopId)),
            ),
          ),
        ),
      ],
      data: (categories) {
        final items = flattenMenuItems(categories);

        if (items.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                headline: 'No menu items yet',
                description: 'Add your first dish to start building the menu.',
                icon: Icons.restaurant_menu,
                actionLabel: 'Add First Menu Item',
                onAction: () => _openAddMenuItem(context),
              ),
            ),
          ];
        }

        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final entry = items[index];
                return MenuManageItemTile(
                  item: entry.item,
                  categoryName: entry.categoryName,
                  onEdit: () => _openEditMenuItem(context, entry),
                  onDelete: () => _confirmDelete(context, ref, entry),
                );
              },
            ),
          ),
        ];
      },
    );
  }

  Future<void> _confirmDeleteShop(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Shop'),
        content: const Text('Are you sure you want to delete this shop?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await ref.read(shopControllerProvider.notifier).deleteShop(shopId);
    if (!context.mounted) return;

    final state = ref.read(shopControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    ref.invalidate(shopsListProvider);
    context.go('/shops');
  }
}
