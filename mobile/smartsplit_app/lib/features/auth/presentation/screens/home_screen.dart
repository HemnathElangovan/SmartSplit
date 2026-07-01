import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/theme_provider.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:smartsplit_app/features/balances/presentation/providers/balance_providers.dart';
import 'package:smartsplit_app/features/balances/presentation/widgets/balance_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final themeMode = ref.watch(themeModeProvider);
    final personalBalance = ref.watch(personalBalanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartSplit'),
        actions: [
          PopupMenuButton<ThemeMode>(
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.dark_mode
                  : themeMode == ThemeMode.light
                      ? Icons.light_mode
                      : Icons.brightness_auto,
            ),
            tooltip: 'Theme',
            onSelected: (mode) =>
                ref.read(themeModeProvider.notifier).setThemeMode(mode),
            itemBuilder: (_) => const [
              PopupMenuItem(value: ThemeMode.system, child: Text('System')),
              PopupMenuItem(value: ThemeMode.light, child: Text('Light')),
              PopupMenuItem(value: ThemeMode.dark, child: Text('Dark')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline),
            onPressed: () => context.push('/change-password'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              ref.invalidate(authStateProvider);
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: authState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${user?.displayName ?? 'User'}!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                user?.email ?? '',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              personalBalance.when(
                loading: () => const SizedBox(
                  height: 80,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.account_balance_wallet_outlined),
                    title: const Text('Balances'),
                    subtitle: const Text('Tap to view your balances'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/balances'),
                  ),
                ),
                data: (balance) => GestureDetector(
                  onTap: () => context.push('/balances'),
                  child: PersonalBalanceCard(balance: balance),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Modules',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    _ModuleCard(
                      icon: Icons.people_outline,
                      label: 'Friends',
                      color: const Color(0xFF2563EB),
                      onTap: () => context.push('/friends'),
                    ),
                    _ModuleCard(
                      icon: Icons.groups_outlined,
                      label: 'Groups',
                      color: const Color(0xFF7C3AED),
                      onTap: () => context.push('/groups'),
                    ),
                    _ModuleCard(
                      icon: Icons.store_outlined,
                      label: 'Shops',
                      color: const Color(0xFF059669),
                      onTap: () => context.push('/shops'),
                    ),
                    _ModuleCard(
                      icon: Icons.receipt_long_outlined,
                      label: 'Expenses',
                      color: const Color(0xFFDC2626),
                      onTap: () => context.push('/expenses'),
                    ),
                    _ModuleCard(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Balances',
                      color: const Color(0xFFF59E0B),
                      onTap: () => context.push('/balances'),
                    ),
                    _ModuleCard(
                      icon: Icons.add_circle_outline,
                      label: 'New Expense',
                      color: const Color(0xFF0891B2),
                      onTap: () => context.push('/expenses/builder'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            label: 'Friends',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Groups',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_outlined),
            label: 'Shops',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Expenses',
          ),
        ],
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              break;
            case 1:
              context.push('/friends');
            case 2:
              context.push('/groups');
            case 3:
              context.push('/shops');
            case 4:
              context.push('/expenses');
          }
        },
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 12),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
