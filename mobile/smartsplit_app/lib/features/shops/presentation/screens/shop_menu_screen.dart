import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/menu_cart_provider.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/shop_providers.dart';
import 'package:smartsplit_app/features/shops/presentation/widgets/menu_item_tile.dart';

class ShopMenuScreen extends ConsumerWidget {
  const ShopMenuScreen({
    super.key,
    required this.shopId,
    this.selectionMode = false,
  });

  final String shopId;
  final bool selectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(shopMenuProvider(shopId));
    final frequentAsync = ref.watch(frequentOrdersProvider(shopId));
    final cart = ref.watch(menuCartProvider);
    final currency = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: Text(selectionMode ? 'Select Items' : 'Menu'),
        actions: [
          if (selectionMode && !cart.isEmpty)
            TextButton(
              onPressed: () {
                ref.read(menuCartProvider.notifier).clear();
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: AsyncValueWidget(
        value: menuAsync,
        onRetry: () => ref.invalidate(shopMenuProvider(shopId)),
        data: (categories) {
          if (categories.isEmpty || categories.every((c) => c.items.isEmpty)) {
            return EmptyState(
              headline: 'No menu items yet',
              description: selectionMode
                  ? 'This shop has no menu items. Add items from Shop Details first.'
                  : 'Add menu items from Shop Details to build this menu.',
              icon: Icons.restaurant_menu,
            );
          }

          final popularItems = categories
              .expand((c) => c.items)
              .where((i) => i.popular && i.available)
              .toList();

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (selectionMode)
                      frequentAsync.when(
                        loading: () => const SizedBox(
                          height: 80,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, __) => const SizedBox.shrink(),
                        data: (frequent) {
                          if (frequent.isEmpty) return const SizedBox.shrink();
                          return _FrequentOrdersSection(
                            items: frequent,
                            currency: currency,
                            cart: cart,
                            shopId: shopId,
                          );
                        },
                      ),
                    if (popularItems.isNotEmpty) ...[
                      Text(
                        'Popular',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 120,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: popularItems.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final item = popularItems[index];
                            final qty =
                                cart.items[item.id]?.quantity ?? 0;
                            return SizedBox(
                              width: 200,
                              child: MenuItemTile(
                                item: item,
                                currency: currency,
                                quantity: qty,
                                compact: true,
                                onAdd: selectionMode
                                    ? () => ref
                                        .read(menuCartProvider.notifier)
                                        .addItem(item)
                                    : null,
                                onRemove: selectionMode
                                    ? () => ref
                                        .read(menuCartProvider.notifier)
                                        .removeItem(item.id)
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    ...categories.map((category) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              category.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          if (category.description != null)
                            Text(
                              category.description!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ...category.items.map((item) {
                            final qty = cart.items[item.id]?.quantity ?? 0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: MenuItemTile(
                                item: item,
                                currency: currency,
                                quantity: qty,
                                onAdd: selectionMode
                                    ? () => ref
                                        .read(menuCartProvider.notifier)
                                        .addItem(item)
                                    : null,
                                onRemove: selectionMode
                                    ? () => ref
                                        .read(menuCartProvider.notifier)
                                        .removeItem(item.id)
                                    : null,
                              ),
                            );
                          }),
                          const SizedBox(height: 8),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              if (selectionMode)
                MenuCartSummaryBar(
                  onConfirm: () => context.pop(cart.toExpenseItems()),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FrequentOrdersSection extends ConsumerWidget {
  const _FrequentOrdersSection({
    required this.items,
    required this.currency,
    required this.cart,
    required this.shopId,
  });

  final List<FrequentlyOrderedItem> items;
  final NumberFormat currency;
  final MenuCartState cart;
  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.history, size: 18),
            const SizedBox(width: 6),
            Text(
              'Frequent Orders',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...items.take(3).map((frequent) {
          final menuItem = frequent.toMenuItem(shopId);
          final qty = cart.items[menuItem.id]?.quantity ?? 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: MenuItemTile(
              item: menuItem,
              currency: currency,
              quantity: qty,
              compact: true,
              onAdd: () =>
                  ref.read(menuCartProvider.notifier).addItem(menuItem),
              onRemove: () =>
                  ref.read(menuCartProvider.notifier).removeItem(menuItem.id),
            ),
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }
}
