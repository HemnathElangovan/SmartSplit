import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/shop_providers.dart';

class ShopDetailsScreen extends ConsumerWidget {
  const ShopDetailsScreen({super.key, required this.shopId});

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopAsync = ref.watch(shopDetailProvider(shopId));
    final actionState = ref.watch(shopControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restaurant_menu),
            onPressed: () => context.push('/shops/$shopId/menu'),
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/shops/$shopId/edit'),
          ),
        ],
      ),
      body: AsyncValueWidget(
        value: shopAsync,
        onRetry: () => ref.invalidate(shopDetailProvider(shopId)),
        data: (shop) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(shop.name, style: Theme.of(context).textTheme.headlineSmall),
              if (shop.description != null) ...[
                const SizedBox(height: 8),
                Text(shop.description!),
              ],
              const SizedBox(height: 24),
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
                    ListTile(
                      leading: const Icon(Icons.restaurant_menu),
                      title: const Text('Menu'),
                      subtitle: Text('${shop.categories.length} categories'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/shops/$shopId/menu'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.push('/shops/$shopId/menu'),
                icon: const Icon(Icons.restaurant_menu),
                label: const Text('View Menu'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: actionState.isLoading
                    ? null
                    : () => _confirmDelete(context, ref),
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
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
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
